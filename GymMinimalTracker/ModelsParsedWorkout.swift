//
//  ParsedWorkout.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation

/// Result of parsing a workout line
struct ParsedWorkout {
    let exerciseName: String
    let sets: Int
    let reps: Int?
    let weight: Double
    let unit: String
    
    init(exerciseName: String, sets: Int, reps: Int?, weight: Double, unit: String) {
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.unit = unit
    }
}

/// Errors that can occur during parsing
enum WorkoutParseError: Error, Equatable {
    case emptyInput
    case noExerciseName
    case noSetsFound
    case noWeightFound
    case invalidSetsFormat
    case invalidRepsFormat
    case invalidWeightFormat
    case setsOutOfRange
    case repsOutOfRange
    case weightOutOfRange
    
    var localizedDescription: String {
        switch self {
        case .emptyInput:
            return "Input cannot be empty"
        case .noExerciseName:
            return "Could not find exercise name"
        case .noSetsFound:
            return "Could not find number of sets (e.g., 3x5 or 3 sets)"
        case .noWeightFound:
            return "Could not find weight (e.g., 120kg or 135lb)"
        case .invalidSetsFormat:
            return "Invalid sets format"
        case .invalidRepsFormat:
            return "Invalid reps format"
        case .invalidWeightFormat:
            return "Invalid weight format"
        case .setsOutOfRange:
            return "Sets must be between 1 and 99"
        case .repsOutOfRange:
            return "Reps must be between 1 and 999"
        case .weightOutOfRange:
            return "Weight must be between 0 and 9999"
        }
    }
}
