//
//  ScheduledWorkoutRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Scheduled Workout Repository Protocol
protocol ScheduledWorkoutRepositoryProtocol: BaseRepository where Model == ScheduledWorkout {
    func fetchScheduledWorkouts(for date: Date) async throws -> [ScheduledWorkout]
    func fetchScheduledWorkouts(from startDate: Date, to endDate: Date) async throws -> [ScheduledWorkout]
    func fetchWeeklySchedule(for date: Date) async throws -> [Date: [ScheduledWorkout]]
    func fetchPrimaryPlanForDate(_ date: Date) async throws -> ScheduledWorkout?
    func fetchBackupPlansForDate(_ date: Date) async throws -> [ScheduledWorkout]
    func scheduleWorkout(_ workout: Workout, for date: Date, isPrimary: Bool) async throws -> ScheduledWorkout
    func completeScheduledWorkout(_ scheduledWorkout: ScheduledWorkout, with session: WorkoutSession) async throws
}

// MARK: - Scheduled Workout Repository Implementation
@MainActor
final class ScheduledWorkoutRepository: BaseRepositoryImpl<ScheduledWorkout>, ScheduledWorkoutRepositoryProtocol {
    
    func fetchScheduledWorkouts(for date: Date) async throws -> [ScheduledWorkout] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<ScheduledWorkout>(
            predicate: #Predicate<ScheduledWorkout> { scheduled in
                scheduled.scheduledDate >= startOfDay && scheduled.scheduledDate < endOfDay
            },
            sortBy: [
                SortDescriptor<ScheduledWorkout>(\.createdAt)
            ]
        )
        
        return try context.fetch(descriptor).sorted { lhs, rhs in
            lhs.isPrimaryPlan
        }
    }
    
    func fetchScheduledWorkouts(from startDate: Date, to endDate: Date) async throws -> [ScheduledWorkout] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ScheduledWorkout>(
            predicate: #Predicate<ScheduledWorkout> { scheduled in
                scheduled.scheduledDate >= startDate && scheduled.scheduledDate <= endDate
            },
            sortBy: [SortDescriptor<ScheduledWorkout>(\.scheduledDate)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchWeeklySchedule(for date: Date = Date.now) async throws -> [Date: [ScheduledWorkout]] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else {
            return [:]
        }
        
        let scheduledWorkouts = try await fetchScheduledWorkouts(
            from: weekInterval.start,
            to: weekInterval.end
        )
        
        var weekDict: [Date: [ScheduledWorkout]] = [:]
        
        // Initialize with empty arrays for each day of the week
        for i in 0..<7 {
            if let day = calendar.date(byAdding: .day, value: i, to: weekInterval.start) {
                let dayStart = calendar.startOfDay(for: day)
                weekDict[dayStart] = []
            }
        }
        
        // Group scheduled workouts by day
        for scheduled in scheduledWorkouts {
            let dayStart = calendar.startOfDay(for: scheduled.scheduledDate)
            weekDict[dayStart]?.append(scheduled)
        }
        
        return weekDict
    }
    
    func fetchPrimaryPlanForDate(_ date: Date) async throws -> ScheduledWorkout? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<ScheduledWorkout>(
            predicate: #Predicate<ScheduledWorkout> { scheduled in
                scheduled.scheduledDate >= startOfDay &&
                scheduled.scheduledDate < endOfDay &&
                scheduled.isPrimaryPlan == true
            }
        )
        return try context.fetch(descriptor).first
    }
    
    func fetchBackupPlansForDate(_ date: Date) async throws -> [ScheduledWorkout] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<ScheduledWorkout>(
            predicate: #Predicate<ScheduledWorkout> { scheduled in
                scheduled.scheduledDate >= startOfDay &&
                scheduled.scheduledDate < endOfDay &&
                scheduled.isPrimaryPlan == false
            },
            sortBy: [SortDescriptor<ScheduledWorkout>(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }
    
    func scheduleWorkout(_ workout: Workout, for date: Date, isPrimary: Bool = true) async throws -> ScheduledWorkout {
        let scheduled = ScheduledWorkout(
            workout: workout,
            scheduledDate: date,
            isPrimaryPlan: isPrimary
        )
        
        try await create(scheduled)
        return scheduled
    }
    
    func completeScheduledWorkout(_ scheduledWorkout: ScheduledWorkout, with session: WorkoutSession) async throws {
        scheduledWorkout.complete(with: session)
        try await update(scheduledWorkout)
    }
}
