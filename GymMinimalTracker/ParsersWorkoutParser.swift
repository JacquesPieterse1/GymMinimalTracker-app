//
//  WorkoutParser.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation

/// Rule-based parser for workout entry text
struct WorkoutParser {

    /// Parse multiple workout lines from a multi-line string
    /// - Parameter text: Multi-line text where each line is a workout entry
    /// - Returns: Array of (lineNumber, lineText, result) for each non-empty line
    static func parseMultipleLines(_ text: String) -> [(line: Int, text: String, result: Result<ParsedWorkout, WorkoutParseError>)] {
        let lines = text.components(separatedBy: .newlines)
        var results: [(line: Int, text: String, result: Result<ParsedWorkout, WorkoutParseError>)] = []

        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }

            do {
                let parsed = try parseWorkoutLine(trimmed)
                results.append((line: index + 1, text: trimmed, result: .success(parsed)))
            } catch let error as WorkoutParseError {
                results.append((line: index + 1, text: trimmed, result: .failure(error)))
            } catch {
                results.append((line: index + 1, text: trimmed, result: .failure(.emptyInput)))
            }
        }

        return results
    }

    /// Parse a workout line into a structured ParsedWorkout
    /// - Parameter input: Raw workout text (e.g., "Bench press 3x5 120kg")
    /// - Returns: ParsedWorkout with extracted components
    /// - Throws: WorkoutParseError if parsing fails
    static func parseWorkoutLine(_ input: String) throws -> ParsedWorkout {
        // Trim whitespace
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Check for empty input
        guard !trimmed.isEmpty else {
            throw WorkoutParseError.emptyInput
        }
        
        // Extract weight and unit first (last number with optional unit)
        let (weight, unit, remainingAfterWeight) = try extractWeight(from: trimmed)
        
        // Extract sets and reps from what remains
        let (sets, reps, remainingAfterSets) = try extractSetsAndReps(from: remainingAfterWeight)
        
        // Everything before sets/reps is the exercise name
        let exerciseName = remainingAfterSets
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !exerciseName.isEmpty else {
            throw WorkoutParseError.noExerciseName
        }
        
        return ParsedWorkout(
            exerciseName: exerciseName,
            sets: sets,
            reps: reps,
            weight: weight,
            unit: unit
        )
    }
    
    // MARK: - Private Parsing Helpers
    
    /// Extract weight and unit from the end of the string
    /// Returns: (weight, unit, remainingString)
    private static func extractWeight(from input: String) throws -> (Double, String, String) {
        // First, try to find a number with a unit (kg, lb, lbs)
        let withUnitPattern = #"(\d+(?:\.\d+)?)\s*(kg|lb|lbs)\s*$"#
        let withUnitRegex = try! NSRegularExpression(pattern: withUnitPattern, options: .caseInsensitive)
        let range = NSRange(input.startIndex..., in: input)
        
        if let match = withUnitRegex.firstMatch(in: input, options: [], range: range) {
            // Found weight with unit - this is definitely a weight
            let weightRange = Range(match.range(at: 1), in: input)!
            let weightString = String(input[weightRange])
            
            guard let weight = Double(weightString) else {
                throw WorkoutParseError.invalidWeightFormat
            }
            
            guard weight > 0 && weight < 10000 else {
                throw WorkoutParseError.weightOutOfRange
            }
            
            let unitRange = Range(match.range(at: 2), in: input)!
            var unit = String(input[unitRange]).lowercased()
            // Normalize "lbs" to "lb"
            if unit == "lbs" {
                unit = "lb"
            }
            
            // Remove the weight portion from the string
            let remainingEndIndex = input.index(input.startIndex, offsetBy: match.range.location)
            let remaining = String(input[..<remainingEndIndex])
            
            return (weight, unit, remaining)
        }
        
        // No unit found - try to find a standalone number that's NOT part of AxB pattern
        // Look for a number that appears after sets/reps info
        let standalonePattern = #"(\d+(?:\.\d+)?)\s*$"#
        let standaloneRegex = try! NSRegularExpression(pattern: standalonePattern, options: [])
        
        if let match = standaloneRegex.firstMatch(in: input, options: [], range: range) {
            // Check if this number comes AFTER an AxB pattern
            let matchLocation = match.range.location
            let beforeMatch = String(input[..<input.index(input.startIndex, offsetBy: matchLocation)])
            
            // Check if there's an AxB pattern before this number
            let axbPattern = #"\d+\s*[x×]\s*\d+"#
            let axbRegex = try! NSRegularExpression(pattern: axbPattern, options: .caseInsensitive)
            let axbRange = NSRange(beforeMatch.startIndex..., in: beforeMatch)
            
            if axbRegex.firstMatch(in: beforeMatch, options: [], range: axbRange) != nil {
                // There's an AxB pattern before this, so this number is likely the weight
                let weightRange = Range(match.range(at: 1), in: input)!
                let weightString = String(input[weightRange])
                
                guard let weight = Double(weightString) else {
                    throw WorkoutParseError.invalidWeightFormat
                }
                
                guard weight > 0 && weight < 10000 else {
                    throw WorkoutParseError.weightOutOfRange
                }
                
                // Remove the weight portion from the string
                let remainingEndIndex = input.index(input.startIndex, offsetBy: match.range.location)
                let remaining = String(input[..<remainingEndIndex])
                
                return (weight, "kg", remaining)
            }
        }
        
        // No valid weight found
        throw WorkoutParseError.noWeightFound
    }
    
    /// Extract sets and reps from the string
    /// Returns: (sets, reps, remainingString)
    private static func extractSetsAndReps(from input: String) throws -> (Int, Int?, String) {
        var workingInput = input.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Pattern 1: AxB format (e.g., "3x5" or "3×5")
        // Check for @ symbol prefix and remove it
        workingInput = workingInput.replacingOccurrences(of: "@", with: "")
        
        let axbPattern = #"(\d+)\s*[x×]\s*(\d+)"#
        if let axbRegex = try? NSRegularExpression(pattern: axbPattern, options: .caseInsensitive),
           let match = axbRegex.matches(in: workingInput, options: [], range: NSRange(workingInput.startIndex..., in: workingInput)).last {
            
            let setsRange = Range(match.range(at: 1), in: workingInput)!
            let repsRange = Range(match.range(at: 2), in: workingInput)!
            
            guard let sets = Int(workingInput[setsRange]),
                  let reps = Int(workingInput[repsRange]) else {
                throw WorkoutParseError.invalidSetsFormat
            }
            
            guard sets > 0 && sets < 100 else {
                throw WorkoutParseError.setsOutOfRange
            }
            
            guard reps > 0 && reps < 1000 else {
                throw WorkoutParseError.repsOutOfRange
            }
            
            // Remove the AxB portion
            let remainingEndIndex = workingInput.index(workingInput.startIndex, offsetBy: match.range.location)
            let remaining = String(workingInput[..<remainingEndIndex])
            
            return (sets, reps, remaining)
        }
        
        // Pattern 2: "X sets" format (e.g., "3 sets")
        let setsPattern = #"(\d+)\s+sets?"#
        if let setsRegex = try? NSRegularExpression(pattern: setsPattern, options: .caseInsensitive),
           let match = setsRegex.matches(in: workingInput, options: [], range: NSRange(workingInput.startIndex..., in: workingInput)).last {
            
            let setsRange = Range(match.range(at: 1), in: workingInput)!
            
            guard let sets = Int(workingInput[setsRange]) else {
                throw WorkoutParseError.invalidSetsFormat
            }
            
            guard sets > 0 && sets < 100 else {
                throw WorkoutParseError.setsOutOfRange
            }
            
            // Remove the "X sets" portion
            let remainingEndIndex = workingInput.index(workingInput.startIndex, offsetBy: match.range.location)
            let remaining = String(workingInput[..<remainingEndIndex])
            
            return (sets, nil, remaining)
        }
        
        // Pattern 3: Just a number (assume it's sets)
        let numberPattern = #"(\d+)"#
        if let numberRegex = try? NSRegularExpression(pattern: numberPattern, options: []),
           let match = numberRegex.matches(in: workingInput, options: [], range: NSRange(workingInput.startIndex..., in: workingInput)).last {
            
            let setsRange = Range(match.range(at: 1), in: workingInput)!
            
            guard let sets = Int(workingInput[setsRange]) else {
                throw WorkoutParseError.invalidSetsFormat
            }
            
            guard sets > 0 && sets < 100 else {
                throw WorkoutParseError.setsOutOfRange
            }
            
            // Remove the number portion
            let remainingEndIndex = workingInput.index(workingInput.startIndex, offsetBy: match.range.location)
            let remaining = String(workingInput[..<remainingEndIndex])
            
            return (sets, nil, remaining)
        }
        
        throw WorkoutParseError.noSetsFound
    }
}
