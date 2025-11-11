//
//  PushupTrackerApp.swift
//  Pushup Tracker 2025
//
//  Created by Stephen Liddle on 9/18/24.
//

import SwiftUI
import SwiftData

@main
struct PushupTrackerApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: WorkoutReport.self)

            // Populate seed data if database is empty
            populateSeedDataIfNeeded()
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            PushupTrackerView()
                .modelContainer(for: PushupWorkout.self)
        }
        .modelContainer(modelContainer)
    }

    //
    // Populate seed data from the original PushupModel if the database is empty
    //
    private func populateSeedDataIfNeeded() {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<WorkoutReport>()

        do {
            let existingWorkouts = try context.fetch(descriptor)

            // Only add seed data if database is empty
            if existingWorkouts.isEmpty {
                addSeedData(to: context)
            }
        } catch {
            print("Failed to check for existing workouts: \(error)")
        }
    }

    //
    // Add the seed data from the original PushupModel implementation
    //
    private func addSeedData(to context: ModelContext) {
        let seedWorkouts = [
            (count: 50, day: 3, month: 8, year: 2024),
            (count: 100, day: 5, month: 8, year: 2024),
            (count: 50, day: 6, month: 8, year: 2024),
            (count: 50, day: 7, month: 8, year: 2024),
            (count: 100, day: 9, month: 8, year: 2024),
            (count: 100, day: 11, month: 8, year: 2024),
            (count: 50, day: 12, month: 8, year: 2024),
            (count: 50, day: 13, month: 8, year: 2024),
            (count: 100, day: 15, month: 8, year: 2024),
            (count: 100, day: 17, month: 8, year: 2024),
            (count: 100, day: 19, month: 8, year: 2024),
            (count: 25, day: 22, month: 8, year: 2024),
            (count: 100, day: 23, month: 8, year: 2024),
            (count: 100, day: 24, month: 8, year: 2024),
            (count: 100, day: 27, month: 8, year: 2024),
            (count: 115, day: 29, month: 8, year: 2024),
            (count: 138, day: 31, month: 8, year: 2024),
            (count: 128, day: 2, month: 9, year: 2024),
            (count: 104, day: 5, month: 9, year: 2024),
            (count: 50, day: 6, month: 9, year: 2024),
            (count: 170, day: 7, month: 9, year: 2024),
            (count: 100, day: 11, month: 9, year: 2024),
            (count: 50, day: 12, month: 9, year: 2024),
            (count: 100, day: 14, month: 9, year: 2024),
            (count: 100, day: 16, month: 9, year: 2024)
        ]

        for workout in seedWorkouts {
            var dateComponents = DateComponents()
            dateComponents.day = workout.day
            dateComponents.month = workout.month
            dateComponents.year = workout.year

            if let date = Calendar.current.date(from: dateComponents) {
                let workoutReport = WorkoutReport(count: workout.count, date: date)
                context.insert(workoutReport)
            }
        }

        do {
            try context.save()
            print("Seed data populated successfully")
        } catch {
            print("Failed to save seed data: \(error)")
        }
    }
}
