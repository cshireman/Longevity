//
//  ExerciseRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Exercise Repository Protocol
protocol ExerciseRepositoryProtocol: BaseRepository where Model == Exercise {
    func fetchExercisesForWorkout(_ workout: Workout) async throws -> [Exercise]
    func fetchExercisesByName(_ name: String) async throws -> [Exercise]
    func createExerciseForWorkout(_ workout: Workout, name: String, targetSets: Int, targetReps: Int?, targetDuration: Int?, targetWeight: Double?) async throws -> Exercise
}

// MARK: - Exercise Repository Implementation
@MainActor
final class ExerciseRepository: BaseRepositoryImpl<Exercise>, ExerciseRepositoryProtocol {
    
    func fetchExercisesForWorkout(_ workout: Workout) async throws -> [Exercise] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Exercise>(
            predicate: #Predicate<Exercise> { exercise in
                exercise.workout?.persistentModelID == workout.persistentModelID
            },
            sortBy: [SortDescriptor(\.order)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchExercisesByName(_ name: String) async throws -> [Exercise] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Exercise>(
            predicate: #Predicate<Exercise> { exercise in
                exercise.name.localizedStandardContains(name)
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }

    func createExerciseForWorkout(_ workout: Workout, name: String, targetSets: Int, targetReps: Int? = nil, targetDuration: Int? = nil, targetWeight: Double? = nil) async throws -> Exercise {
        let nextOrder = workout.exercises.count
        let exercise = Exercise(
            name: name,
            targetSets: targetSets,
            order: nextOrder,
            targetReps: targetReps,
            targetDuration: targetDuration,
            targetWeight: targetWeight
        )
        exercise.workout = workout
        workout.exercises.append(exercise)
        
        try await create(exercise)
        return exercise
    }
}
