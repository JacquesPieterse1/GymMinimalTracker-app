//
//  WorkoutEntry+ParsedWorkout.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation

extension WorkoutEntry {
    /// Create a WorkoutEntry from a ParsedWorkout result
    /// - Parameters:
    ///   - parsed: The parsed workout data
    ///   - rawInput: The original input string
    ///   - performedAt: When the workout was performed (defaults to now)
    ///   - notes: Optional notes
    convenience init(
        from parsed: ParsedWorkout,
        rawInput: String,
        performedAt: Date = Date(),
        notes: String? = nil
    ) {
        self.init(
            exerciseName: parsed.exerciseName,
            sets: parsed.sets,
            reps: parsed.reps,
            weight: parsed.weight,
            unit: parsed.unit,
            performedAt: performedAt,
            notes: notes,
            rawInput: rawInput
        )
    }
}
