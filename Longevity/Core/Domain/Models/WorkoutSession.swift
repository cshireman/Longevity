//
//  WorkoutSession.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class WorkoutSession {
    var startTime: Date
    var endTime: Date?
    var isCompleted: Bool
    var notes: String?
    var perceivedExertion: Int? // 1-10 scale
    
    // Relationships
    var user: User?
    var workout: Workout?
    @Relationship(deleteRule: .cascade) var exerciseRecords: [ExerciseRecord] = []
    
    init(workout: Workout) {
        self.startTime = Date.now
        self.isCompleted = false
        self.workout = workout
    }
    
    var duration: TimeInterval {
        guard let endTime = endTime else {
            return Date.now.timeIntervalSince(startTime)
        }
        return endTime.timeIntervalSince(startTime)
    }
    
    var durationText: String {
        let duration = self.duration
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func completeSession() {
        self.endTime = Date.now
        self.isCompleted = true
        
        // Update user's streak
        user?.updateStreak()
    }
}

@Model
final class ExerciseRecord {
    var completedSets: Int
    var actualReps: [Int] = [] // Array of reps per set
    var actualWeight: [Double] = [] // Array of weights per set
    var actualDuration: [Int] = [] // Array of durations per set (in seconds)
    var notes: String?
    var skipped: Bool
    
    // Relationships
    var session: WorkoutSession?
    var exercise: Exercise?
    
    init(exercise: Exercise) {
        self.exercise = exercise
        self.completedSets = 0
        self.skipped = false
    }
    
    func addSet(reps: Int? = nil, weight: Double? = nil, duration: Int? = nil) {
        if let reps = reps {
            actualReps.append(reps)
        }
        if let weight = weight {
            actualWeight.append(weight)
        }
        if let duration = duration {
            actualDuration.append(duration)
        }
        completedSets += 1
    }
    
    var isCompleted: Bool {
        !skipped && completedSets > 0
    }
}