//
//  ScheduledWorkout.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class ScheduledWorkout {
    var scheduledDate: Date
    var isCompleted: Bool
    var isPrimaryPlan: Bool // true for main plan, false for backup
    var createdAt: Date
    var completedAt: Date?
    
    // Relationships
    var workout: Workout?
    var dailyTask: DailyTask?
    var session: WorkoutSession?
    
    init(workout: Workout, scheduledDate: Date, isPrimaryPlan: Bool = true) {
        self.workout = workout
        self.scheduledDate = scheduledDate
        self.isPrimaryPlan = isPrimaryPlan
        self.isCompleted = false
        self.createdAt = Date.now
    }
    
    func complete(with session: WorkoutSession) {
        self.session = session
        self.isCompleted = true
        self.completedAt = Date.now
        self.dailyTask?.complete()
    }
    
    var dayOfWeek: String {
        scheduledDate.formatted(.dateTime.weekday(.abbreviated))
    }
    
    var isToday: Bool {
        Calendar.current.isDate(scheduledDate, inSameDayAs: Date.now)
    }
    
    var isPast: Bool {
        scheduledDate < Date.now && !isToday
    }
    
    var weekday: Int {
        Calendar.current.component(.weekday, from: scheduledDate)
    }
}

// MARK: - Weekly Schedule Management
extension ScheduledWorkout {
    static func weeklySchedule(for date: Date = Date.now) -> [ScheduledWorkout] {
        // This would typically be fetched from the database
        // For now, returning empty array - implement with actual fetch logic
        return []
    }
    
    static func schedulesForWeek(containing date: Date) -> [Date: [ScheduledWorkout]] {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? date
        
        var weekDict: [Date: [ScheduledWorkout]] = [:]
        
        // Initialize with empty arrays for each day of the week
        for i in 0..<7 {
            if let day = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                weekDict[day] = []
            }
        }
        
        return weekDict
    }
}