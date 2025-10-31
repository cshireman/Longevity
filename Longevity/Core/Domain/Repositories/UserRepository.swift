//
//  UserRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - User Repository Protocol
protocol UserRepositoryProtocol: BaseRepository where Model == User {
    func getCurrentUser() async throws -> User?
    func createDefaultUser(name: String) async throws -> User
    func updateStreak(for user: User, date: Date) async throws
    func fetchUsersWithGoals() async throws -> [User]
}

// MARK: - User Repository Implementation
@MainActor
final class UserRepository: BaseRepositoryImpl<User>, UserRepositoryProtocol {
    
    func getCurrentUser() async throws -> User? {
        let context = container.mainContext
        let descriptor = FetchDescriptor<User>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let users = try context.fetch(descriptor)
        return users.first
    }
    
    func createDefaultUser(name: String) async throws -> User {
        let user = User(name: name)
        try await create(user)
        return user
    }
    
    func updateStreak(for user: User, date: Date = Date.now) async throws {
        user.updateStreak(for: date)
        try await update(user)
    }
    
    func fetchUsersWithGoals() async throws -> [User] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<User>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor).filter { !$0.goals.isEmpty }
    }
}