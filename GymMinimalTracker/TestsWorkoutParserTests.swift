//
//  WorkoutParserTests.swift
//  GymMinimalTrackerTests
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Testing
@testable import GymMinimalTracker

@Suite("Workout Parser Tests")
struct WorkoutParserTests {
    
    // MARK: - Success Cases
    
    @Test("Parse basic AxB format with kg")
    func parseBasicAxBWithKg() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3x5 120kg")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 120.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse AxB format with @ symbol")
    func parseAxBWithAtSymbol() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3x5 @120kg")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 120.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse 'X sets' format")
    func parseXSetsFormat() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3 sets 120kg")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == nil)
        #expect(result.weight == 120.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse with space before unit")
    func parseWithSpaceBeforeUnit() throws {
        let result = try WorkoutParser.parseWorkoutLine("Squat 5x5 100 kg")
        
        #expect(result.exerciseName == "Squat")
        #expect(result.sets == 5)
        #expect(result.reps == 5)
        #expect(result.weight == 100.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse single rep format")
    func parseSingleRepFormat() throws {
        let result = try WorkoutParser.parseWorkoutLine("Deadlift 1x5 140kg")
        
        #expect(result.exerciseName == "Deadlift")
        #expect(result.sets == 1)
        #expect(result.reps == 5)
        #expect(result.weight == 140.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse abbreviated exercise name")
    func parseAbbreviatedExerciseName() throws {
        let result = try WorkoutParser.parseWorkoutLine("OHP 3x8 50kg")
        
        #expect(result.exerciseName == "OHP")
        #expect(result.sets == 3)
        #expect(result.reps == 8)
        #expect(result.weight == 50.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse with default unit (no unit specified)")
    func parseWithDefaultUnit() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench 3 sets 60")
        
        #expect(result.exerciseName == "Bench")
        #expect(result.sets == 3)
        #expect(result.reps == nil)
        #expect(result.weight == 60.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse with lb unit")
    func parseWithLbUnit() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3x5 135lb")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 135.0)
        #expect(result.unit == "lb")
    }
    
    @Test("Parse with lbs unit (plural)")
    func parseWithLbsUnit() throws {
        let result = try WorkoutParser.parseWorkoutLine("Squat 5x5 225lbs")
        
        #expect(result.exerciseName == "Squat")
        #expect(result.sets == 5)
        #expect(result.reps == 5)
        #expect(result.weight == 225.0)
        #expect(result.unit == "lb")
    }
    
    @Test("Parse with decimal weight")
    func parseWithDecimalWeight() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3x5 62.5kg")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 62.5)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse multi-word exercise name")
    func parseMultiWordExerciseName() throws {
        let result = try WorkoutParser.parseWorkoutLine("Incline Bench Press 4x6 80kg")
        
        #expect(result.exerciseName == "Incline Bench Press")
        #expect(result.sets == 4)
        #expect(result.reps == 6)
        #expect(result.weight == 80.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse with extra whitespace")
    func parseWithExtraWhitespace() throws {
        let result = try WorkoutParser.parseWorkoutLine("  Bench press   3x5   120kg  ")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 120.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse with × (multiplication symbol)")
    func parseWithMultiplicationSymbol() throws {
        let result = try WorkoutParser.parseWorkoutLine("Squat 5×5 100kg")
        
        #expect(result.exerciseName == "Squat")
        #expect(result.sets == 5)
        #expect(result.reps == 5)
        #expect(result.weight == 100.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse high rep scheme")
    func parseHighRepScheme() throws {
        let result = try WorkoutParser.parseWorkoutLine("Leg Extension 3x20 40kg")
        
        #expect(result.exerciseName == "Leg Extension")
        #expect(result.sets == 3)
        #expect(result.reps == 20)
        #expect(result.weight == 40.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse 'set' singular form")
    func parseSetSingularForm() throws {
        let result = try WorkoutParser.parseWorkoutLine("Plank 1 set 45kg")
        
        #expect(result.exerciseName == "Plank")
        #expect(result.sets == 1)
        #expect(result.reps == nil)
        #expect(result.weight == 45.0)
        #expect(result.unit == "kg")
    }
    
    // MARK: - Failure Cases
    
    @Test("Empty input throws error")
    func emptyInputThrowsError() {
        #expect(throws: WorkoutParseError.emptyInput) {
            try WorkoutParser.parseWorkoutLine("")
        }
    }
    
    @Test("Whitespace only input throws error")
    func whitespaceOnlyInputThrowsError() {
        #expect(throws: WorkoutParseError.emptyInput) {
            try WorkoutParser.parseWorkoutLine("   ")
        }
    }
    
    @Test("Missing weight throws error")
    func missingWeightThrowsError() {
        #expect(throws: WorkoutParseError.noWeightFound) {
            try WorkoutParser.parseWorkoutLine("Bench press 3x5")
        }
    }
    
    @Test("Missing sets throws error")
    func missingSetsThrowsError() {
        #expect(throws: WorkoutParseError.noSetsFound) {
            try WorkoutParser.parseWorkoutLine("Bench press 120kg")
        }
    }
    
    @Test("No exercise name throws error")
    func noExerciseNameThrowsError() {
        #expect(throws: WorkoutParseError.noExerciseName) {
            try WorkoutParser.parseWorkoutLine("3x5 120kg")
        }
    }
    
    @Test("Zero weight throws error")
    func zeroWeightThrowsError() {
        #expect(throws: WorkoutParseError.weightOutOfRange) {
            try WorkoutParser.parseWorkoutLine("Bench press 3x5 0kg")
        }
    }
    
    @Test("Negative weight throws error")
    func negativeWeightThrowsError() {
        #expect(throws: WorkoutParseError.weightOutOfRange) {
            try WorkoutParser.parseWorkoutLine("Bench press 3x5 -50kg")
        }
    }
    
    @Test("Zero sets throws error")
    func zeroSetsThrowsError() {
        #expect(throws: WorkoutParseError.setsOutOfRange) {
            try WorkoutParser.parseWorkoutLine("Bench press 0x5 120kg")
        }
    }
    
    @Test("Zero reps throws error")
    func zeroRepsThrowsError() {
        #expect(throws: WorkoutParseError.repsOutOfRange) {
            try WorkoutParser.parseWorkoutLine("Bench press 3x0 120kg")
        }
    }
    
    @Test("Extremely high weight throws error")
    func extremelyHighWeightThrowsError() {
        #expect(throws: WorkoutParseError.weightOutOfRange) {
            try WorkoutParser.parseWorkoutLine("Bench press 3x5 99999kg")
        }
    }
    
    // MARK: - Edge Cases
    
    @Test("Parse with case-insensitive unit")
    func parseWithCaseInsensitiveUnit() throws {
        let result = try WorkoutParser.parseWorkoutLine("Bench press 3x5 120KG")
        
        #expect(result.exerciseName == "Bench press")
        #expect(result.weight == 120.0)
        #expect(result.unit == "kg")
    }
    
    @Test("Parse exercise with numbers in name")
    func parseExerciseWithNumbersInName() throws {
        // This is a tricky case - numbers in exercise names
        // The parser should take the FIRST occurrence of sets pattern
        let result = try WorkoutParser.parseWorkoutLine("21s Bicep Curl 3x5 20kg")
        
        #expect(result.exerciseName == "21s Bicep Curl")
        #expect(result.sets == 3)
        #expect(result.reps == 5)
        #expect(result.weight == 20.0)
    }
}
