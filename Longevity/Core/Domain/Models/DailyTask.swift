//
//  DailyTask.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class DailyTask {
    var title: String
    var taskDescription: String?
    var type: TaskType
    var isCompleted: Bool
    var createdAt: Date
    var dueDate: Date
    var completedAt: Date?
    var estimatedDuration: Int? // in minutes
    var priority: TaskPriority
    
    // Relationships
    var user: User?
    var scheduledWorkout: ScheduledWorkout?
    
    init(title: String, type: TaskType, dueDate: Date, description: String? = nil, estimatedDuration: Int? = nil, priority: TaskPriority = .medium) {
        self.title = title
        self.taskDescription = description
        self.type = type
        self.dueDate = dueDate
        self.isCompleted = false
        self.createdAt = Date.now
        self.estimatedDuration = estimatedDuration
        self.priority = priority
    }
    
    func complete() {
        self.isCompleted = true
        self.completedAt = Date.now
    }
    
    var durationText: String? {
        guard let duration = estimatedDuration else { return nil }
        return "\(duration) mins"
    }
    
    var isOverdue: Bool {
        !isCompleted && dueDate < Date.now
    }
}

enum TaskType: String, CaseIterable, Codable {
    case workout = "Workout"
    case cardio = "Cardio"
    case progressLogging = "Progress Logging"
    case recovery = "Recovery"
    case nutrition = "Nutrition"
    case general = "General"
    
    var icon: String {
        switch self {
        case .workout: return "dumbbell"
        case .cardio: return "figure.run"
        case .progressLogging: return "chart.line.uptrend.xyaxis"
        case .recovery: return "bed.double"
        case .nutrition: return "fork.knife"
        case .general: return "checkmark.circle"
        }
    }
    
    var color: Color {
        switch self {
        case .workout: return .green
        case .cardio: return .red
        case .progressLogging: return .purple
        case .recovery: return .blue
        case .nutrition: return .orange
        case .general: return .gray
        }
    }
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
    
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }
}