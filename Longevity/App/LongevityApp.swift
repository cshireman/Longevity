//
//  LongevityApp.swift
//  Longevity
//
//  Created by Chris Shireman on 10/23/25.
//

import SwiftUI
import SwiftData

@main
struct LongevityApp: App {
    private var container: ModelContainer = ModelContainerHelper.shared.container

    init() {
        setupDependencies()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }

    private func setupDependencies() {
        // Initialize repositories with the shared container
        let container = ModelContainerHelper.shared.container
        
        InjectedValues[\.userRepository] = UserRepository(container: container)
        InjectedValues[\.goalRepository] = GoalRepository(container: container)
        InjectedValues[\.workoutRepository] = WorkoutRepository(container: container)
        InjectedValues[\.exerciseRepository] = ExerciseRepository(container: container)
        InjectedValues[\.workoutSessionRepository] = WorkoutSessionRepository(container: container)
        InjectedValues[\.exerciseRecordRepository] = ExerciseRecordRepository(container: container)
        InjectedValues[\.dailyTaskRepository] = DailyTaskRepository(container: container)
        InjectedValues[\.scheduledWorkoutRepository] = ScheduledWorkoutRepository(container: container)
        InjectedValues[\.progressMetricsRepository] = ProgressMetricsRepository(container: container)
    }
}
