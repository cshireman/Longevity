//
//  SampleData.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

/// Helper class to create sample data for development and testing
final class SampleDataManager {
    
    static func createSampleUser(in context: ModelContext) -> User {
        let user = User(name: "Chris")
        user.currentStreakDays = 279
        user.longestStreakDays = 365
        user.lastWorkoutDate = Calendar.current.date(byAdding: .day, value: -1, to: Date.now)
        
        // Add sample goal
        let goal = Goal(
            title: "Your Goal",
            description: "Increase And Retain Strength As I Age.",
            category: .strength
        )
        goal.user = user
        user.goals.append(goal)
        
        context.insert(user)
        return user
    }
    
    static func createSampleWorkouts(in context: ModelContext) -> [Workout] {
        var workouts: [Workout] = []
        
        // Full Body Bodyweight Workout
        let fullBodyWorkout = Workout(
            name: "(PLAN B) Full Body BW 1",
            type: .bodyweight,
            estimatedDuration: 44,
            difficulty: .intermediate,
            description: "Complete full body bodyweight workout"
        )
        
        // Add some sample exercises
        let pushUps = Exercise(name: "Push-ups", targetSets: 3, order: 1, targetReps: 15)
        let squats = Exercise(name: "Bodyweight Squats", targetSets: 3, order: 2, targetReps: 20)
        let plank = Exercise(name: "Plank Hold", targetSets: 3, order: 3, targetDuration: 30)
        
        pushUps.workout = fullBodyWorkout
        squats.workout = fullBodyWorkout
        plank.workout = fullBodyWorkout
        
        fullBodyWorkout.exercises.append(contentsOf: [pushUps, squats, plank])
        
        // Cardio workout
        let cardioWorkout = Workout(
            name: "Cardio - Steady State",
            type: .cardio,
            estimatedDuration: 30,
            difficulty: .beginner,
            description: "Run and let me know how it goes!"
        )
        
        let running = Exercise(name: "Steady State Run", targetSets: 1, order: 1, targetDuration: 1800) // 30 minutes
        running.workout = cardioWorkout
        cardioWorkout.exercises.append(running)
        
        workouts.append(contentsOf: [fullBodyWorkout, cardioWorkout])
        
        for workout in workouts {
            context.insert(workout)
        }
        
        return workouts
    }
    
    static func createSampleDailyTasks(for user: User, workouts: [Workout], in context: ModelContext) {
        let today = Date.now
        
        // Progress logging task
        let progressTask = DailyTask(
            title: "Log your progress",
            type: .progressLogging,
            dueDate: today,
            description: "Log Bodyweight, Waist Circumference, Happiness Level, Joint Health, Sleep",
            estimatedDuration: 3,
            priority: .medium
        )
        progressTask.user = user
        user.dailyTasks.append(progressTask)
        
        // Cardio task
        let cardioTask = DailyTask(
            title: "Cardio - Steady State",
            type: .cardio,
            dueDate: today,
            description: "Run and let me know how it goes!",
            priority: .high
        )
        cardioTask.user = user
        user.dailyTasks.append(cardioTask)
        
        // Workout task
        if let fullBodyWorkout = workouts.first {
            let workoutTask = DailyTask(
                title: fullBodyWorkout.name,
                type: .workout,
                dueDate: today,
                estimatedDuration: fullBodyWorkout.estimatedDuration,
                priority: .high
            )
            workoutTask.user = user
            user.dailyTasks.append(workoutTask)
            
            // Create scheduled workout
            let scheduledWorkout = ScheduledWorkout(
                workout: fullBodyWorkout,
                scheduledDate: today,
                isPrimaryPlan: true
            )
            workoutTask.scheduledWorkout = scheduledWorkout
            context.insert(scheduledWorkout)
        }
        
        // Backup plan
        if workouts.count > 1, let backupWorkout = workouts.first {
            let backupScheduled = ScheduledWorkout(
                workout: backupWorkout,
                scheduledDate: today,
                isPrimaryPlan: false
            )
            context.insert(backupScheduled)
        }
        
        for task in user.dailyTasks {
            context.insert(task)
        }
    }
    
    static func createSampleWeeklySchedule(workouts: [Workout], in context: ModelContext) {
        let calendar = Calendar.current
        let today = Date.now
        
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start else { return }
        
        // Create schedule for the week
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                let weekday = calendar.component(.weekday, from: date)
                
                // Schedule workouts on specific days
                switch weekday {
                case 1, 3, 5: // Sunday, Tuesday, Thursday - strength
                    if let strengthWorkout = workouts.first(where: { $0.type == .bodyweight }) {
                        let scheduled = ScheduledWorkout(
                            workout: strengthWorkout,
                            scheduledDate: date,
                            isPrimaryPlan: true
                        )
                        context.insert(scheduled)
                    }
                case 2, 4, 6: // Monday, Wednesday, Friday - cardio
                    if let cardioWorkout = workouts.first(where: { $0.type == .cardio }) {
                        let scheduled = ScheduledWorkout(
                            workout: cardioWorkout,
                            scheduledDate: date,
                            isPrimaryPlan: true
                        )
                        context.insert(scheduled)
                    }
                default:
                    break // Rest day
                }
            }
        }
    }
    
    /// Creates a complete sample dataset
    static func createSampleData(in context: ModelContext) {
        // Check if sample data already exists
        let userFetch = FetchDescriptor<User>()
        if let existingUsers = try? context.fetch(userFetch), !existingUsers.isEmpty {
            return // Sample data already exists
        }
        
        let user = createSampleUser(in: context)
        let workouts = createSampleWorkouts(in: context)
        createSampleDailyTasks(for: user, workouts: workouts, in: context)
        createSampleWeeklySchedule(workouts: workouts, in: context)
        
        // Save the context
        try? context.save()
    }
}