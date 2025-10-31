//
//  User.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class User {
    var name: String
    var profileImageData: Data?
    var createdAt: Date
    var currentStreakDays: Int
    var longestStreakDays: Int
    var lastWorkoutDate: Date?
    
    // Computed property for streak display
    var streakDisplayText: String {
        "\(currentStreakDays) days"
    }
    
    // Relationships
    @Relationship(deleteRule: .cascade) var goals: [Goal] = []
    @Relationship(deleteRule: .cascade) var workoutSessions: [WorkoutSession] = []
    @Relationship(deleteRule: .cascade) var dailyTasks: [DailyTask] = []
    
    init(name: String, profileImageData: Data? = nil) {
        self.name = name
        self.profileImageData = profileImageData
        self.createdAt = Date.now
        self.currentStreakDays = 0
        self.longestStreakDays = 0
        self.lastWorkoutDate = nil
    }
    
    /// Updates streak based on workout completion
    func updateStreak(for date: Date = Date.now) {
        let calendar = Calendar.current
        
        if let lastWorkout = lastWorkoutDate {
            let daysBetween = calendar.dateComponents([.day], from: lastWorkout, to: date).day ?? 0
            
            if daysBetween == 1 {
                // Consecutive day - increment streak
                currentStreakDays += 1
                if currentStreakDays > longestStreakDays {
                    longestStreakDays = currentStreakDays
                }
            } else if daysBetween > 1 {
                // Streak broken - reset
                currentStreakDays = 1
            }
            // If daysBetween == 0, same day workout - no change
        } else {
            // First workout
            currentStreakDays = 1
            longestStreakDays = 1
        }
        
        lastWorkoutDate = date
    }
}