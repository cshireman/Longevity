//
//  WorkoutSessionRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Workout Session Repository Protocol
protocol WorkoutSessionRepositoryProtocol: BaseRepository where Model == WorkoutSession {
    func fetchSessionsForUser(_ user: User) async throws -> [WorkoutSession]
    func fetchSessionsForWorkout(_ workout: Workout) async throws -> [WorkoutSession]
    func fetchActiveSession() async throws -> WorkoutSession?
    func fetchCompletedSessions() async throws -> [WorkoutSession]
    func startSession(for workout: Workout, user: User) async throws -> WorkoutSession
    func completeSession(_ session: WorkoutSession) async throws
    func fetchSessionsInDateRange(from startDate: Date, to endDate: Date) async throws -> [WorkoutSession]
}

// MARK: - Workout Session Repository Implementation
@MainActor
final class WorkoutSessionRepository: BaseRepositoryImpl<WorkoutSession>, WorkoutSessionRepositoryProtocol {
    
    func fetchSessionsForUser(_ user: User) async throws -> [WorkoutSession] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.user?.persistentModelID == user.persistentModelID
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchSessionsForWorkout(_ workout: Workout) async throws -> [WorkoutSession] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.workout?.persistentModelID == workout.persistentModelID
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchActiveSession() async throws -> WorkoutSession? {
        let context = container.mainContext
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.isCompleted == false
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor).first
    }
    
    func fetchCompletedSessions() async throws -> [WorkoutSession] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.isCompleted == true
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func startSession(for workout: Workout, user: User) async throws -> WorkoutSession {
        let session = WorkoutSession(workout: workout)
        session.user = user
        user.workoutSessions.append(session)
        
        // Create exercise records for each exercise in the workout
        for exercise in workout.exercises {
            let record = ExerciseRecord(exercise: exercise)
            record.session = session
            session.exerciseRecords.append(record)
        }
        
        try await create(session)
        return session
    }
    
    func completeSession(_ session: WorkoutSession) async throws {
        session.completeSession()
        try await update(session)
    }
    
    func fetchSessionsInDateRange(from startDate: Date, to endDate: Date) async throws -> [WorkoutSession] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.startTime >= startDate && session.startTime <= endDate
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
}