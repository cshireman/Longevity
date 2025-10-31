//
//  DailyTaskRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Daily Task Repository Protocol
protocol DailyTaskRepositoryProtocol: BaseRepository where Model == DailyTask {
    func fetchTasksForUser(_ user: User) async throws -> [DailyTask]
    func fetchTasksForDate(_ date: Date) async throws -> [DailyTask]
    func fetchTasksForUser(_ user: User, on date: Date) async throws -> [DailyTask]
    func fetchOverdueTasks(for user: User) async throws -> [DailyTask]
    func fetchCompletedTasks(for user: User) async throws -> [DailyTask]
    func fetchTasksByType(_ type: TaskType, for user: User) async throws -> [DailyTask]
    func completeTask(_ task: DailyTask) async throws
    func createTaskForUser(_ user: User, title: String, type: TaskType, dueDate: Date, description: String?, estimatedDuration: Int?, priority: TaskPriority) async throws -> DailyTask
}

// MARK: - Daily Task Repository Implementation
@MainActor
final class DailyTaskRepository: BaseRepositoryImpl<DailyTask>, DailyTaskRepositoryProtocol {
    
    func fetchTasksForUser(_ user: User) async throws -> [DailyTask] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.user?.persistentModelID == user.persistentModelID
            },
            sortBy: [
                SortDescriptor(\.dueDate),
                SortDescriptor(\.priority, order: .reverse)
            ]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchTasksForDate(_ date: Date) async throws -> [DailyTask] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.dueDate >= startOfDay && task.dueDate < endOfDay
            },
            sortBy: [SortDescriptor(\.priority, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchTasksForUser(_ user: User, on date: Date) async throws -> [DailyTask] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.user?.persistentModelID == user.persistentModelID &&
                task.dueDate >= startOfDay && task.dueDate < endOfDay
            },
            sortBy: [SortDescriptor(\.priority, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchOverdueTasks(for user: User) async throws -> [DailyTask] {
        let now = Date.now
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.user?.persistentModelID == user.persistentModelID &&
                task.isCompleted == false &&
                task.dueDate < now
            },
            sortBy: [SortDescriptor(\.dueDate)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchCompletedTasks(for user: User) async throws -> [DailyTask] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.user?.persistentModelID == user.persistentModelID &&
                task.isCompleted == true
            },
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchTasksByType(_ type: TaskType, for user: User) async throws -> [DailyTask] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<DailyTask>(
            predicate: #Predicate<DailyTask> { task in
                task.user?.persistentModelID == user.persistentModelID &&
                task.type == type
            },
            sortBy: [SortDescriptor(\.dueDate)]
        )
        return try context.fetch(descriptor)
    }
    
    func completeTask(_ task: DailyTask) async throws {
        task.complete()
        try await update(task)
    }
    
    func createTaskForUser(_ user: User, title: String, type: TaskType, dueDate: Date, description: String? = nil, estimatedDuration: Int? = nil, priority: TaskPriority = .medium) async throws -> DailyTask {
        let task = DailyTask(
            title: title,
            type: type,
            dueDate: dueDate,
            description: description,
            estimatedDuration: estimatedDuration,
            priority: priority
        )
        task.user = user
        user.dailyTasks.append(task)
        
        try await create(task)
        return task
    }
}