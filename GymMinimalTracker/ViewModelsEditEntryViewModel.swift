//
//  EditEntryViewModel.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation
import SwiftData

@Observable
final class EditEntryViewModel {
    // MARK: - State
    var exerciseName: String
    var sets: Int
    var reps: Int?
    var weight: Double
    var unit: String
    var performedAt: Date
    var notes: String
    var errorMessage: String?
    var isLoading: Bool = false
    
    // MARK: - Dependencies
    private let entry: WorkoutEntry
    private let modelContext: ModelContext
    
    // MARK: - Initialization
    init(entry: WorkoutEntry, modelContext: ModelContext) {
        self.entry = entry
        self.modelContext = modelContext
        
        // Initialize editable state from entry
        self.exerciseName = entry.exerciseName
        self.sets = entry.sets
        self.reps = entry.reps
        self.weight = entry.weight
        self.unit = entry.unit
        self.performedAt = entry.performedAt
        self.notes = entry.notes ?? ""
    }
    
    // MARK: - Public Methods
    
    /// Save changes to the entry
    /// - Returns: true if successful, false otherwise
    @discardableResult
    func saveChanges() -> Bool {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        // Validation
        guard !exerciseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Exercise name cannot be empty"
            return false
        }
        
        guard sets > 0 && sets < 100 else {
            errorMessage = "Sets must be between 1 and 99"
            return false
        }
        
        if let reps = reps {
            guard reps > 0 && reps < 1000 else {
                errorMessage = "Reps must be between 1 and 999"
                return false
            }
        }
        
        guard weight > 0 && weight < 10000 else {
            errorMessage = "Weight must be between 0 and 9999"
            return false
        }
        
        guard unit == "kg" || unit == "lb" else {
            errorMessage = "Unit must be kg or lb"
            return false
        }
        
        // Update the entry
        entry.exerciseName = exerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.sets = sets
        entry.reps = reps
        entry.weight = weight
        entry.unit = unit
        entry.performedAt = performedAt
        entry.notes = notes.isEmpty ? nil : notes
        
        // Save context
        do {
            try modelContext.save()
            return true
        } catch {
            errorMessage = "Failed to save changes: \(error.localizedDescription)"
            return false
        }
    }
    
    /// Delete the entry
    /// - Returns: true if successful, false otherwise
    @discardableResult
    func deleteEntry() -> Bool {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        do {
            modelContext.delete(entry)
            try modelContext.save()
            return true
        } catch {
            errorMessage = "Failed to delete entry: \(error.localizedDescription)"
            return false
        }
    }
    
    /// Reset to original values
    func reset() {
        exerciseName = entry.exerciseName
        sets = entry.sets
        reps = entry.reps
        weight = entry.weight
        unit = entry.unit
        performedAt = entry.performedAt
        notes = entry.notes ?? ""
        errorMessage = nil
    }
    
    /// Toggle between kg and lb
    func toggleUnit() {
        if unit == "kg" {
            // Convert kg to lb (1 kg = 2.20462 lb)
            weight = weight * 2.20462
            unit = "lb"
        } else {
            // Convert lb to kg
            weight = weight / 2.20462
            unit = "kg"
        }
        
        // Round to 1 decimal place
        weight = round(weight * 10) / 10
    }
    
    /// Check if there are unsaved changes
    /// - Returns: true if current state differs from entry
    func hasUnsavedChanges() -> Bool {
        return exerciseName != entry.exerciseName ||
               sets != entry.sets ||
               reps != entry.reps ||
               weight != entry.weight ||
               unit != entry.unit ||
               performedAt != entry.performedAt ||
               (notes.isEmpty ? nil : notes) != entry.notes
    }
    
    /// Get formatted display string
    /// - Returns: Summary of the entry
    func displaySummary() -> String {
        let repsDisplay = reps.map { "\(sets)×\($0)" } ?? "\(sets) sets"
        return "\(exerciseName) • \(repsDisplay) • \(weight)\(unit)"
    }
    
    /// Clear error message
    func clearError() {
        errorMessage = nil
    }
}
