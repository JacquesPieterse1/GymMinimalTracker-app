//
//  HomeViewModel.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation
import SwiftData

@Observable
final class HomeViewModel {
    // MARK: - State
    var inputText: String = ""
    var errorMessage: String?
    var successMessage: String?
    var lineErrors: [(line: Int, text: String, error: String)] = []
    var isLoading: Bool = false

    // MARK: - Dependencies
    private let modelContext: ModelContext

    // MARK: - Initialization
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Public Methods

    /// Add workout entries from multi-line text input.
    /// Each non-empty line is parsed as a separate workout.
    /// - Returns: Number of successfully saved entries
    @discardableResult
    func addEntries(fromText text: String) -> Int {
        errorMessage = nil
        successMessage = nil
        lineErrors = []
        isLoading = true
        defer { isLoading = false }

        let results = WorkoutParser.parseMultipleLines(text)

        guard !results.isEmpty else {
            errorMessage = "Enter at least one workout."
            return 0
        }

        var savedCount = 0

        for item in results {
            switch item.result {
            case .success(let parsed):
                let entry = WorkoutEntry(
                    from: parsed,
                    rawInput: item.text,
                    performedAt: Date(),
                    notes: nil
                )
                modelContext.insert(entry)
                savedCount += 1
            case .failure(let error):
                lineErrors.append((line: item.line, text: item.text, error: error.localizedDescription))
            }
        }

        if savedCount > 0 {
            do {
                try modelContext.save()
            } catch {
                errorMessage = "Failed to save: \(error.localizedDescription)"
                return 0
            }
        }

        if savedCount > 0 && lineErrors.isEmpty {
            successMessage = "\(savedCount) workout\(savedCount == 1 ? "" : "s") saved"
            inputText = ""
        } else if savedCount > 0 && !lineErrors.isEmpty {
            successMessage = "\(savedCount) saved, \(lineErrors.count) failed"
        } else {
            errorMessage = "No workouts could be parsed."
        }

        return savedCount
    }

    /// Clear messages
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
        lineErrors = []
    }

    /// Fetch recent workout entries
    func fetchRecentEntries(limit: Int = 20) -> [WorkoutEntry] {
        let descriptor = FetchDescriptor<WorkoutEntry>(
            sortBy: [SortDescriptor(\.performedAt, order: .reverse)]
        )

        do {
            let allEntries = try modelContext.fetch(descriptor)
            return Array(allEntries.prefix(limit))
        } catch {
            return []
        }
    }

    /// Fetch unique exercise names sorted alphabetically
    func fetchExerciseNames() -> [String] {
        let descriptor = FetchDescriptor<WorkoutEntry>()

        do {
            let entries = try modelContext.fetch(descriptor)
            let uniqueNames = Set(entries.map { $0.exerciseName })
            return uniqueNames.sorted()
        } catch {
            return []
        }
    }

    /// Get count of entries for a specific exercise
    func entryCount(for exerciseName: String) -> Int {
        let predicate = #Predicate<WorkoutEntry> { entry in
            entry.exerciseName == exerciseName
        }

        let descriptor = FetchDescriptor<WorkoutEntry>(predicate: predicate)

        do {
            let entries = try modelContext.fetch(descriptor)
            return entries.count
        } catch {
            return 0
        }
    }
}
