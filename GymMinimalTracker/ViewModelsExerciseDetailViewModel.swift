//
//  ExerciseDetailViewModel.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation
import SwiftData

@Observable
final class ExerciseDetailViewModel {
    // MARK: - State
    let exerciseName: String
    var entries: [WorkoutEntry] = []
    var isLoading: Bool = false
    var errorMessage: String?
    
    // MARK: - Dependencies
    private let modelContext: ModelContext
    
    // MARK: - Initialization
    init(exerciseName: String, modelContext: ModelContext) {
        self.exerciseName = exerciseName
        self.modelContext = modelContext
        loadEntries()
    }
    
    // MARK: - Public Methods
    
    /// Load all entries for this exercise
    func loadEntries() {
        isLoading = true
        defer { isLoading = false }
        
        let predicate = #Predicate<WorkoutEntry> { entry in
            entry.exerciseName == exerciseName
        }
        
        let descriptor = FetchDescriptor<WorkoutEntry>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.performedAt, order: .reverse)]
        )
        
        do {
            entries = try modelContext.fetch(descriptor)
            errorMessage = nil
        } catch {
            errorMessage = "Failed to load entries: \(error.localizedDescription)"
            entries = []
        }
    }
    
    /// Get the personal record (PR) for weight lifted
    /// - Returns: The highest weight entry, or nil if no entries
    func personalRecord() -> WorkoutEntry? {
        return entries.max(by: { $0.weight < $1.weight })
    }
    
    /// Get personal record weight value
    /// - Returns: Formatted string of PR weight, or "N/A"
    func personalRecordDisplay() -> String {
        guard let pr = personalRecord() else {
            return "N/A"
        }
        return "\(pr.weight)\(pr.unit) on \(pr.performedAt.formatted(date: .abbreviated, time: .omitted))"
    }
    
    /// Get the most recent entry
    /// - Returns: The most recent entry, or nil if no entries
    func mostRecentEntry() -> WorkoutEntry? {
        return entries.first // Already sorted by performedAt descending
    }
    
    /// Calculate total volume (sets × reps × weight) for all entries
    /// - Returns: Total volume
    func totalVolume() -> Double {
        return entries.reduce(0.0) { total, entry in
            let reps = Double(entry.reps ?? 0)
            let sets = Double(entry.sets)
            let weight = entry.weight
            return total + (sets * reps * weight)
        }
    }
    
    /// Get total number of workouts
    /// - Returns: Count of entries
    func totalWorkouts() -> Int {
        return entries.count
    }
    
    /// Get individual chart data points (each entry is a point), sorted by date ascending
    func chartDataPoints() -> [(id: UUID, date: Date, weight: Double)] {
        entries
            .sorted { $0.performedAt < $1.performedAt }
            .map { (id: $0.id, date: $0.performedAt, weight: $0.weight) }
    }
    
    /// Get the trend (improving, declining, stable)
    /// - Returns: String describing the trend
    func weightTrend() -> String {
        guard entries.count >= 2 else {
            return "Not enough data"
        }
        
        let recentEntries = Array(entries.prefix(5))
        let olderEntries = Array(entries.dropFirst(5).prefix(5))
        
        guard !olderEntries.isEmpty else {
            return "Not enough data"
        }
        
        let recentAvg = recentEntries.map { $0.weight }.reduce(0, +) / Double(recentEntries.count)
        let olderAvg = olderEntries.map { $0.weight }.reduce(0, +) / Double(olderEntries.count)
        
        let difference = recentAvg - olderAvg
        let percentChange = (difference / olderAvg) * 100
        
        if percentChange > 2 {
            return "📈 Improving (+\(String(format: "%.1f", percentChange))%)"
        } else if percentChange < -2 {
            return "📉 Declining (\(String(format: "%.1f", percentChange))%)"
        } else {
            return "➡️ Stable"
        }
    }
    
    /// Refresh entries (call after modifications)
    func refresh() {
        loadEntries()
    }
}
