//
//  GoalRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Goal Repository Protocol
protocol GoalRepositoryProtocol: BaseRepository where Model == Goal {
    func fetchGoalsForUser(_ user: User) async throws -> [Goal]
    func fetchActiveGoals() async throws -> [Goal]
    func fetchGoalsByCategory(_ category: GoalCategory) async throws -> [Goal]
    func toggleGoalActive(_ goal: Goal) async throws
    func createGoalForUser(_ user: User, title: String, description: String, category: GoalCategory, targetDate: Date?) async throws -> Goal
}

// MARK: - Goal Repository Implementation
@MainActor
final class GoalRepository: BaseRepositoryImpl<Goal>, GoalRepositoryProtocol {
    
    func fetchGoalsForUser(_ user: User) async throws -> [Goal] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Goal>(
            predicate: #Predicate<Goal> { goal in
                goal.user?.persistentModelID == user.persistentModelID
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchActiveGoals() async throws -> [Goal] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Goal>(
            predicate: #Predicate<Goal> { goal in
                goal.isActive == true
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchGoalsByCategory(_ category: GoalCategory) async throws -> [Goal] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Goal>(
            predicate: #Predicate<Goal> { goal in
                goal.category == category && goal.isActive == true
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func toggleGoalActive(_ goal: Goal) async throws {
        goal.isActive.toggle()
        try await update(goal)
    }
    
    func createGoalForUser(_ user: User, title: String, description: String, category: GoalCategory, targetDate: Date? = nil) async throws -> Goal {
        let goal = Goal(title: title, description: description, category: category, targetDate: targetDate)
        goal.user = user
        user.goals.append(goal)
        try await create(goal)
        return goal
    }
}