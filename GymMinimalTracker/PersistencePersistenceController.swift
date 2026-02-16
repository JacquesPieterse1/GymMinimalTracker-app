//
//  PersistenceController.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation
import SwiftData

/// Centralized controller for managing SwiftData persistence
final class PersistenceController {
    /// Shared singleton instance for production use
    static let shared = PersistenceController()
    
    /// Preview instance with in-memory storage for SwiftUI previews
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        
        // Add sample data for previews
        let context = controller.container.mainContext
        
        let sampleEntries = [
            WorkoutEntry(
                exerciseName: "Bench Press",
                sets: 3,
                reps: 5,
                weight: 120.0,
                unit: "kg",
                performedAt: Date().addingTimeInterval(-86400 * 2), // 2 days ago
                rawInput: "Bench press 3x5 120kg"
            ),
            WorkoutEntry(
                exerciseName: "Squat",
                sets: 5,
                reps: 5,
                weight: 100.0,
                unit: "kg",
                performedAt: Date().addingTimeInterval(-86400), // 1 day ago
                rawInput: "Squat 5x5 100kg"
            ),
            WorkoutEntry(
                exerciseName: "Bench Press",
                sets: 3,
                reps: 5,
                weight: 125.0,
                unit: "kg",
                performedAt: Date(),
                rawInput: "Bench press 3x5 125kg"
            )
        ]
        
        for entry in sampleEntries {
            context.insert(entry)
        }
        
        return controller
    }()
    
    let container: ModelContainer
    
    /// Initialize the persistence controller
    /// - Parameter inMemory: If true, uses in-memory storage (useful for testing and previews)
    init(inMemory: Bool = false) {
        let schema = Schema([
            WorkoutEntry.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        
        do {
            container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error.localizedDescription)")
        }
    }
}
