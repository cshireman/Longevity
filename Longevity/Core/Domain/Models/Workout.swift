//
//  Workout.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Workout {
    var name: String
    var workoutDescription: String?
    var type: WorkoutType
    var estimatedDuration: Int // in minutes
    var difficulty: DifficultyLevel
    var createdAt: Date
    var isActive: Bool
    
    // Relationships
    @Relationship(deleteRule: .cascade) var exercises: [Exercise] = []
    @Relationship(deleteRule: .nullify) var sessions: [WorkoutSession] = []
    @Relationship(deleteRule: .nullify) var scheduledWorkouts: [ScheduledWorkout] = []
    
    init(name: String, type: WorkoutType, estimatedDuration: Int, difficulty: DifficultyLevel = .intermediate, description: String? = nil) {
        self.name = name
        self.workoutDescription = description
        self.type = type
        self.estimatedDuration = estimatedDuration
        self.difficulty = difficulty
        self.createdAt = Date.now
        self.isActive = true
    }
    
    var durationDisplayText: String {
        "\(estimatedDuration) mins"
    }
}

@Model
final class Exercise {
    var name: String
    var exerciseDescription: String?
    var targetSets: Int
    var targetReps: Int?
    var targetDuration: Int? // in seconds for time-based exercises
    var targetWeight: Double?
    var restPeriod: Int? // in seconds
    var order: Int
    
    // Relationship
    var workout: Workout?
    
    init(name: String, targetSets: Int, order: Int, targetReps: Int? = nil, targetDuration: Int? = nil, targetWeight: Double? = nil, restPeriod: Int? = nil, description: String? = nil) {
        self.name = name
        self.exerciseDescription = description
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.targetDuration = targetDuration
        self.targetWeight = targetWeight
        self.restPeriod = restPeriod
        self.order = order
    }
}

enum WorkoutType: String, CaseIterable, Codable {
    case strength = "Strength Training"
    case cardio = "Cardio"
    case hiit = "HIIT"
    case flexibility = "Flexibility"
    case bodyweight = "Bodyweight"
    case mixed = "Mixed"
    
    var icon: String {
        switch self {
        case .strength: return "dumbbell"
        case .cardio: return "figure.run"
        case .hiit: return "bolt.fill"
        case .flexibility: return "figure.flexibility"
        case .bodyweight: return "figure.strengthtraining.traditional"
        case .mixed: return "figure.mixed.cardio"
        }
    }
    
    var color: Color {
        switch self {
        case .strength: return .green
        case .cardio: return .red
        case .hiit: return .orange
        case .flexibility: return .purple
        case .bodyweight: return .blue
        case .mixed: return .gray
        }
    }
}

enum DifficultyLevel: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}