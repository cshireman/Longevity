//
//  ModelContainerHelper.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//


import Foundation
import SwiftData

@MainActor
final class ModelContainerHelper {
    static let shared = ModelContainerHelper()
    
    var container: ModelContainer {
        do {
            let schema = Schema([
                User.self,
                Goal.self,
                Workout.self,
                Exercise.self,
                WorkoutSession.self,
                ExerciseRecord.self,
                DailyTask.self,
                ScheduledWorkout.self,
                ProgressMetrics.self,
            ])

            let modelConfiguration = ModelConfiguration(schema: schema)
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
