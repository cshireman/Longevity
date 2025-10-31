//
//  Goal.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Goal {
    var title: String
    var goalDescription: String
    var createdAt: Date
    var isActive: Bool
    var targetDate: Date?
    var category: GoalCategory
    
    // Relationship back to user
    var user: User?
    
    init(title: String, description: String, category: GoalCategory = .strength, targetDate: Date? = nil) {
        self.title = title
        self.goalDescription = description
        self.category = category
        self.createdAt = Date.now
        self.isActive = true
        self.targetDate = targetDate
    }
}

enum GoalCategory: String, CaseIterable, Codable {
    case strength = "Strength"
    case cardio = "Cardio"
    case flexibility = "Flexibility"
    case weightLoss = "Weight Loss"
    case muscle = "Muscle Building"
    case endurance = "Endurance"
    case general = "General Health"
    
    var icon: String {
        switch self {
        case .strength: return "dumbbell"
        case .cardio: return "heart.fill"
        case .flexibility: return "figure.flexibility"
        case .weightLoss: return "scalemass"
        case .muscle: return "figure.strengthtraining.traditional"
        case .endurance: return "figure.run"
        case .general: return "heart.text.square"
        }
    }
    
    var color: Color {
        switch self {
        case .strength: return .green
        case .cardio: return .red
        case .flexibility: return .purple
        case .weightLoss: return .blue
        case .muscle: return .orange
        case .endurance: return .cyan
        case .general: return .gray
        }
    }
}