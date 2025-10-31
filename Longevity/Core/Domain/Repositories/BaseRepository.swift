//
//  BaseRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

/// Base protocol for all repositories
protocol BaseRepository {
    associatedtype Model: PersistentModel
    
    var container: ModelContainer { get }
    
    func create(_ model: Model) async throws
    func fetch() async throws -> [Model]
    func update(_ model: Model) async throws
    func delete(_ model: Model) async throws
}

/// Base repository implementation with common CRUD operations
@MainActor
class BaseRepositoryImpl<T: PersistentModel>: BaseRepository {
    typealias Model = T
    
    let container: ModelContainer
    
    init(container: ModelContainer) {
        self.container = container
    }
    
    func create(_ model: T) async throws {
        let context = container.mainContext
        context.insert(model)
        try context.save()
    }
    
    func fetch() async throws -> [T] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<T>()
        return try context.fetch(descriptor)
    }
    
    func update(_ model: T) async throws {
        let context = container.mainContext
        try context.save()
    }
    
    func delete(_ model: T) async throws {
        let context = container.mainContext
        context.delete(model)
        try context.save()
    }
}

// MARK: - Repository Errors
enum RepositoryError: Error, LocalizedError {
    case notFound
    case invalidData
    case saveFailed(Error)
    case deleteFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .notFound:
            return "Item not found"
        case .invalidData:
            return "Invalid data provided"
        case .saveFailed(let error):
            return "Failed to save: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete: \(error.localizedDescription)"
        }
    }
}
