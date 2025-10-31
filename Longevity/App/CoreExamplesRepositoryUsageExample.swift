//
//  RepositoryUsageExample.swift
//  Longevity
//
//  Created by Chris Shireman on 10/31/25.
//

import Foundation
import SwiftUI
internal import Combine

/// Example showing how to use the repositories in your views and view models
struct RepositoryUsageExample: View {
    @Injected(\.userRepository) private var userRepository
    @Injected(\.workoutRepository) private var workoutRepository
    @Injected(\.dailyTaskRepository) private var taskRepository
    
    @State private var currentUser: User?
    @State private var workouts: [Workout] = []
    @State private var todaysTasks: [DailyTask] = []
    
    var body: some View {
        VStack {
            if let user = currentUser {
                Text("Welcome, \(user.name)!")
                Text("Current streak: \(user.streakDisplayText)")
            }
            
            Text("Available Workouts: \(workouts.count)")
            Text("Today's Tasks: \(todaysTasks.count)")
        }
        .task {
            await loadData()
        }
    }
    
    private func loadData() async {
        do {
            // Load current user
            currentUser = try await userRepository.getCurrentUser()
            
            // Load active workouts
            workouts = try await workoutRepository.fetchActiveWorkouts()
            
            // Load today's tasks for the user
            if let user = currentUser {
                todaysTasks = try await taskRepository.fetchTasksForUser(user, on: Date.now)
            }
        } catch {
            print("Error loading data: \(error)")
        }
    }
}

// MARK: - Example View Model
@MainActor
final class ExampleViewModel: ObservableObject {
    @Injected(\.userRepository) private var userRepository
    @Injected(\.workoutRepository) private var workoutRepository
    @Injected(\.workoutSessionRepository) private var sessionRepository
    
    @Published var currentUser: User?
    @Published var activeSession: WorkoutSession?
    
    func startWorkout(_ workout: Workout) async {
        guard let user = currentUser else { return }
        
        do {
            let session = try await sessionRepository.startSession(for: workout, user: user)
            activeSession = session
        } catch {
            print("Error starting workout: \(error)")
        }
    }
    
    func completeWorkout() async {
        guard let session = activeSession else { return }
        
        do {
            try await sessionRepository.completeSession(session)
            activeSession = nil
            
            // Update user streak
            if let user = currentUser {
                try await userRepository.updateStreak(for: user, date: .now)
            }
        } catch {
            print("Error completing workout: \(error)")
        }
    }
}

#Preview {
    RepositoryUsageExample()
}
