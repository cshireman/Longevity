//
//  WorkoutRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Workout Repository Protocol
protocol WorkoutRepositoryProtocol: BaseRepository where Model == Workout {
    func fetchActiveWorkouts() async throws -> [Workout]
    func fetchWorkoutsByType(_ type: WorkoutType) async throws -> [Workout]
    func fetchWorkoutsByDifficulty(_ difficulty: DifficultyLevel) async throws -> [Workout]
    func searchWorkouts(by name: String) async throws -> [Workout]
    func toggleWorkoutActive(_ workout: Workout) async throws
    func duplicateWorkout(_ workout: Workout) async throws -> Workout
}

// MARK: - Workout Repository Implementation
@MainActor
final class WorkoutRepository: BaseRepositoryImpl<Workout>, WorkoutRepositoryProtocol {
    
    func fetchActiveWorkouts() async throws -> [Workout] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { workout in
                workout.isActive == true
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchWorkoutsByType(_ type: WorkoutType) async throws -> [Workout] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { workout in
                workout.type == type && workout.isActive == true
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchWorkoutsByDifficulty(_ difficulty: DifficultyLevel) async throws -> [Workout] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { workout in
                workout.difficulty == difficulty && workout.isActive == true
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
    
    func searchWorkouts(by name: String) async throws -> [Workout] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { workout in
                workout.name.localizedStandardContains(name) && workout.isActive == true
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
    
    func toggleWorkoutActive(_ workout: Workout) async throws {
        workout.isActive.toggle()
        try await update(workout)
    }
    
    func duplicateWorkout(_ workout: Workout) async throws -> Workout {
        let newWorkout = Workout(
            name: "\(workout.name) (Copy)",
            type: workout.type,
            estimatedDuration: workout.estimatedDuration,
            difficulty: workout.difficulty,
            description: workout.workoutDescription
        )
        
        // Copy exercises
        for exercise in workout.exercises {
            let newExercise = Exercise(
                name: exercise.name,
                targetSets: exercise.targetSets,
                order: exercise.order,
                targetReps: exercise.targetReps,
                targetDuration: exercise.targetDuration,
                targetWeight: exercise.targetWeight,
                restPeriod: exercise.restPeriod,
                description: exercise.exerciseDescription
            )
            newExercise.workout = newWorkout
            newWorkout.exercises.append(newExercise)
        }
        
        try await create(newWorkout)
        return newWorkout
    }
}