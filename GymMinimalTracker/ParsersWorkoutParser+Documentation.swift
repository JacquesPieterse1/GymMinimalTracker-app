//
//  WorkoutParser+Documentation.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation

/*
 WorkoutParser Quick Reference
 ==============================
 
 SUPPORTED INPUT FORMATS:
 
 1. Standard AxB Format
    "Bench press 3x5 120kg"
    → Exercise: "Bench press", Sets: 3, Reps: 5, Weight: 120kg
 
 2. With @ Symbol
    "Bench press 3x5 @120kg"
    → Same as above (@ is stripped)
 
 3. Explicit "sets" Keyword
    "Bench press 3 sets 120kg"
    → Exercise: "Bench press", Sets: 3, Reps: nil, Weight: 120kg
 
 4. Spaces in Weight Unit
    "Squat 5x5 100 kg"
    → Exercise: "Squat", Sets: 5, Reps: 5, Weight: 100kg
 
 5. Default Unit (kg)
    "Bench press 3x5 120"
    → Defaults to kg if no unit specified
 
 6. Pounds
    "Bench press 3x5 135lb"
    "Bench press 3x5 135lbs"  (normalized to "lb")
    → Exercise: "Bench press", Sets: 3, Reps: 5, Weight: 135lb
 
 7. Decimal Weights
    "Bench press 3x5 62.5kg"
    → Exercise: "Bench press", Sets: 3, Reps: 5, Weight: 62.5kg
 
 8. Multi-word Exercise Names
    "Incline Bench Press 4x6 80kg"
    → Exercise: "Incline Bench Press", Sets: 4, Reps: 6, Weight: 80kg
 
 9. Abbreviated Names
    "OHP 3x8 50kg"
    → Exercise: "OHP", Sets: 3, Reps: 8, Weight: 50kg
 
 10. Unicode Multiplication Symbol
     "Squat 5×5 100kg"
     → Same as 5x5
 
 VALIDATION RULES:
 
 - Sets: Must be 1-99
 - Reps: Must be 1-999 (or nil)
 - Weight: Must be 0.1-9999
 - Unit: Must be "kg" or "lb" (case-insensitive)
 - Exercise Name: Cannot be empty
 
 PARSING ORDER:
 
 1. Extract weight from the end (rightmost number + unit)
 2. Extract sets/reps from remaining text
 3. Remaining text is the exercise name
 
 ERROR CASES:
 
 ❌ Empty input: ""
 ❌ No exercise name: "3x5 120kg"
 ❌ No sets: "Bench press 120kg"
 ❌ No weight: "Bench press 3x5"
 ❌ Out of range: "Bench press 0x5 120kg"
 ❌ Invalid format: "Bench press xyz 120kg"
 
 EXAMPLES:
 
 try WorkoutParser.parseWorkoutLine("Bench press 3x5 120kg")
 // → ParsedWorkout(exerciseName: "Bench press", sets: 3, reps: 5, weight: 120.0, unit: "kg")
 
 try WorkoutParser.parseWorkoutLine("Squat 5 sets 100kg")
 // → ParsedWorkout(exerciseName: "Squat", sets: 5, reps: nil, weight: 100.0, unit: "kg")
 
 try WorkoutParser.parseWorkoutLine("3x5 120kg")
 // → Throws: WorkoutParseError.noExerciseName
 */
