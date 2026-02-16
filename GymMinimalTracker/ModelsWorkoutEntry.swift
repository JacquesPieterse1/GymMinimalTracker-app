//
//  WorkoutEntry.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation
import SwiftData

@Model
final class WorkoutEntry {
    var id: UUID
    var exerciseName: String
    var sets: Int
    var reps: Int?
    var weight: Double
    var unit: String // "kg" or "lb"
    var performedAt: Date
    var notes: String?
    var rawInput: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        exerciseName: String,
        sets: Int,
        reps: Int? = nil,
        weight: Double,
        unit: String = "kg",
        performedAt: Date = Date(),
        notes: String? = nil,
        rawInput: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.unit = unit
        self.performedAt = performedAt
        self.notes = notes
        self.rawInput = rawInput
        self.createdAt = createdAt
    }
}

// MARK: - Computed Properties
extension WorkoutEntry {
    /// Returns a formatted display string for sets and reps
    var setsRepsDisplay: String {
        if let reps = reps {
            return "\(sets)×\(reps)"
        } else {
            return "\(sets) sets"
        }
    }
    
    /// Returns a formatted display string for weight
    var weightDisplay: String {
        return "\(weight)\(unit)"
    }
    
    /// Returns a full display summary
    var displaySummary: String {
        return "\(exerciseName) • \(setsRepsDisplay) • \(weightDisplay)"
    }
}
