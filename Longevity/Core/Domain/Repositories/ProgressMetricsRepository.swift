//
//  ProgressMetricsRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Progress Metrics Repository Protocol
protocol ProgressMetricsRepositoryProtocol: BaseRepository where Model == ProgressMetrics {
    func fetchMetricsForUser(_ user: User) async throws -> [ProgressMetrics]
    func fetchMetricsForDate(_ date: Date, user: User) async throws -> ProgressMetrics?
    func fetchMetricsInDateRange(from startDate: Date, to endDate: Date, user: User) async throws -> [ProgressMetrics]
    func fetchLatestMetrics(for user: User) async throws -> ProgressMetrics?
    func createOrUpdateMetricsForDate(_ date: Date, user: User) async throws -> ProgressMetrics
    func updateMetric(_ metrics: ProgressMetrics, metric: String, value: Any) async throws
}

// MARK: - Progress Metrics Repository Implementation
@MainActor
final class ProgressMetricsRepository: BaseRepositoryImpl<ProgressMetrics>, ProgressMetricsRepositoryProtocol {
    
    func fetchMetricsForUser(_ user: User) async throws -> [ProgressMetrics] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ProgressMetrics>(
            predicate: #Predicate<ProgressMetrics> { metrics in
                metrics.user?.persistentModelID == user.persistentModelID
            },
            sortBy: [SortDescriptor(\.recordedDate, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchMetricsForDate(_ date: Date, user: User) async throws -> ProgressMetrics? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date
        
        let context = container.mainContext
        let descriptor = FetchDescriptor<ProgressMetrics>(
            predicate: #Predicate<ProgressMetrics> { metrics in
                metrics.user?.persistentModelID == user.persistentModelID &&
                metrics.recordedDate >= startOfDay &&
                metrics.recordedDate < endOfDay
            }
        )
        return try context.fetch(descriptor).first
    }
    
    func fetchMetricsInDateRange(from startDate: Date, to endDate: Date, user: User) async throws -> [ProgressMetrics] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ProgressMetrics>(
            predicate: #Predicate<ProgressMetrics> { metrics in
                metrics.user?.persistentModelID == user.persistentModelID &&
                metrics.recordedDate >= startDate &&
                metrics.recordedDate <= endDate
            },
            sortBy: [SortDescriptor(\.recordedDate)]
        )
        return try context.fetch(descriptor)
    }
    
    func fetchLatestMetrics(for user: User) async throws -> ProgressMetrics? {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ProgressMetrics>(
            predicate: #Predicate<ProgressMetrics> { metrics in
                metrics.user?.persistentModelID == user.persistentModelID
            },
            sortBy: [SortDescriptor(\.recordedDate, order: .reverse)]
        )
        return try context.fetch(descriptor).first
    }
    
    func createOrUpdateMetricsForDate(_ date: Date, user: User) async throws -> ProgressMetrics {
        if let existing = try await fetchMetricsForDate(date, user: user) {
            return existing
        }
        
        let metrics = ProgressMetrics(recordedDate: date)
        metrics.user = user
        try await create(metrics)
        return metrics
    }
    
    func updateMetric(_ metrics: ProgressMetrics, metric: String, value: Any) async throws {
        metrics.updateMetric(metric, value: value)
        try await update(metrics)
    }
}