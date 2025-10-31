//
//  ProgressMetrics.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class ProgressMetrics {
    var recordedDate: Date
    var bodyweight: Double?
    var waistCircumference: Double?
    var happinessLevel: Int? // 1-10 scale
    var jointHealth: Int? // 1-10 scale
    var sleepQuality: Int? // 1-10 scale
    var sleepHours: Double?
    var energyLevel: Int? // 1-10 scale
    var stressLevel: Int? // 1-10 scale
    var notes: String?
    
    // Relationships
    var user: User?
    
    init(recordedDate: Date = Date.now) {
        self.recordedDate = recordedDate
    }
    
    var hasAnyData: Bool {
        bodyweight != nil || 
        waistCircumference != nil || 
        happinessLevel != nil || 
        jointHealth != nil || 
        sleepQuality != nil || 
        sleepHours != nil || 
        energyLevel != nil || 
        stressLevel != nil
    }
    
    var completionPercentage: Double {
        let totalFields = 8
        var completedFields = 0
        
        if bodyweight != nil { completedFields += 1 }
        if waistCircumference != nil { completedFields += 1 }
        if happinessLevel != nil { completedFields += 1 }
        if jointHealth != nil { completedFields += 1 }
        if sleepQuality != nil { completedFields += 1 }
        if sleepHours != nil { completedFields += 1 }
        if energyLevel != nil { completedFields += 1 }
        if stressLevel != nil { completedFields += 1 }
        
        return Double(completedFields) / Double(totalFields)
    }
}

// MARK: - Metric Categories
enum MetricCategory: String, CaseIterable, Codable {
    case physical = "Physical"
    case mental = "Mental"
    case sleep = "Sleep"
    case general = "General"
    
    var icon: String {
        switch self {
        case .physical: return "figure.strengthtraining.traditional"
        case .mental: return "brain.head.profile"
        case .sleep: return "bed.double"
        case .general: return "heart.text.square"
        }
    }
    
    var color: Color {
        switch self {
        case .physical: return .blue
        case .mental: return .purple
        case .sleep: return .indigo
        case .general: return .gray
        }
    }
}

// MARK: - Progress Tracking Helpers
extension ProgressMetrics {
    static var defaultMetricsForToday: [String] {
        return [
            "Bodyweight",
            "Waist Circumference", 
            "Happiness Level",
            "Joint Health",
            "Sleep"
        ]
    }
    
    func updateMetric(_ metric: String, value: Any) {
        switch metric.lowercased() {
        case "bodyweight":
            if let weight = value as? Double {
                self.bodyweight = weight
            }
        case "waist circumference":
            if let waist = value as? Double {
                self.waistCircumference = waist
            }
        case "happiness level":
            if let happiness = value as? Int {
                self.happinessLevel = max(1, min(10, happiness))
            }
        case "joint health":
            if let joint = value as? Int {
                self.jointHealth = max(1, min(10, joint))
            }
        case "sleep quality":
            if let sleep = value as? Int {
                self.sleepQuality = max(1, min(10, sleep))
            }
        case "sleep hours":
            if let hours = value as? Double {
                self.sleepHours = max(0, min(24, hours))
            }
        case "energy level":
            if let energy = value as? Int {
                self.energyLevel = max(1, min(10, energy))
            }
        case "stress level":
            if let stress = value as? Int {
                self.stressLevel = max(1, min(10, stress))
            }
        default:
            break
        }
    }
}