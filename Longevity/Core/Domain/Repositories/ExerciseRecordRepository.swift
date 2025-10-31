//
//  ExerciseRecordRepository.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftData

// MARK: - Exercise Record Repository Protocol
protocol ExerciseRecordRepositoryProtocol: BaseRepository where Model == ExerciseRecord {
    func fetchRecordsForSession(_ session: WorkoutSession) async throws -> [ExerciseRecord]
    func fetchRecordsForExercise(_ exercise: Exercise) async throws -> [ExerciseRecord]
    func addSetToRecord(_ record: ExerciseRecord, reps: Int?, weight: Double?, duration: Int?) async throws
    func markRecordAsSkipped(_ record: ExerciseRecord) async throws
    func fetchPersonalRecords(for exercise: Exercise) async throws -> ExerciseRecord?
}

// MARK: - Exercise Record Repository Implementation
@MainActor
final class ExerciseRecordRepository: BaseRepositoryImpl<ExerciseRecord>, ExerciseRecordRepositoryProtocol {
    
    func fetchRecordsForSession(_ session: WorkoutSession) async throws -> [ExerciseRecord] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ExerciseRecord>(
            predicate: #Predicate<ExerciseRecord> { record in
                record.session?.persistentModelID == session.persistentModelID
            }
        )
        return try context.fetch(descriptor)
    }
    
    func fetchRecordsForExercise(_ exercise: Exercise) async throws -> [ExerciseRecord] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ExerciseRecord>(
            predicate: #Predicate<ExerciseRecord> { record in
                record.exercise?.persistentModelID == exercise.persistentModelID
            },
            sortBy: [SortDescriptor(\.session?.startTime, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func addSetToRecord(_ record: ExerciseRecord, reps: Int? = nil, weight: Double? = nil, duration: Int? = nil) async throws {
        record.addSet(reps: reps, weight: weight, duration: duration)
        try await update(record)
    }
    
    func markRecordAsSkipped(_ record: ExerciseRecord) async throws {
        record.skipped = true
        try await update(record)
    }
    
    func fetchPersonalRecords(for exercise: Exercise) async throws -> ExerciseRecord? {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ExerciseRecord>(
            predicate: #Predicate<ExerciseRecord> { record in
                record.exercise?.persistentModelID == exercise.persistentModelID &&
                record.isCompleted == true
            },
            sortBy: [SortDescriptor(\.session?.startTime, order: .reverse)]
        )
        
        let records = try context.fetch(descriptor)
        
        // Find the record with the highest weight or longest duration
        return records.max { record1, record2 in
            let maxWeight1 = record1.actualWeight.max() ?? 0
            let maxWeight2 = record2.actualWeight.max() ?? 0
            
            if maxWeight1 != maxWeight2 {
                return maxWeight1 < maxWeight2
            }
            
            let maxDuration1 = record1.actualDuration.max() ?? 0
            let maxDuration2 = record2.actualDuration.max() ?? 0
            return maxDuration1 < maxDuration2
        }
    }
}