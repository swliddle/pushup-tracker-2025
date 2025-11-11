//
//  PushupViewModel.swift
//  Pushup Tracker 2024
//
//  Created by Stephen Liddle on 9/18/24.
//

import Foundation
import SwiftData

//
// A ViewModel is a class that provides the connection between the View layer and
// the Model layer.  It may interpret the Model for the View and provide functions
// to perform user intents.  It also has supporting logic to accomplish these tasks.
// ViewModels inherit from ObservableObject and publish updates to certain variables
// so the View can observe and notice when a change has been made and the View may
// need to re-render.
//
// The PushupViewModel provides access to three parts of the Model:
//   (1) pushupsThatCount (the total number of pushups the user has done that
//       count in this year's Pushups for Kyle campaign)
//   (2) totalCount (the total number of pushups the user has done overall)
//   (3) workoutReports (a list of WorkoutReports that represent all the workouts
//       recorded by the user)
//
// The PushupViewModel has three user intent functions:
//   (1) append WorkoutReport (add a WorkoutReport to the database)
//   (2) removeWorkoutReport at index (delete the indicated WorkoutReport record)
//   (3) update count for workoutReport (change the count record for the given
//       WorkoutReport)
//
// The rest of the code here is business logic and support code.
//
@Observable class PushupViewModel: ContextReferencing {
    
    //
    // These are symbolic constants we use throughout this class.  You should use
    // symbolic constants instead of literal constants most of the time because
    // the symbol describes what the literal value means.  For example, secondsPerDay
    // is more understandable than 86400 (60 seconds * 60 mintues * 24 hours).
    // A nested struct (private when possible) is the best practice pattern for
    // declaring symbolic constants in Swift.
    //
    private struct Constants {
        static let calendar = Calendar.current
        
        static let maxDaysPerMonth = 31
        
        static let maxDailyPushupsForKyle = 50
        static let maxDateValueForKyle = 11 * maxDaysPerMonth + 10
        static let minDateValueForKyle = 8 * maxDaysPerMonth + 3
        
        static let secondsPerDay: TimeInterval = 60 * 60 * 24
    }
    
    //
    // A private variable can only be used in this class.  This is an instance variable,
    // meaning that each PushupViewModel created has its own dateFormatter variable.
    //
    private let dateFormatter = DateFormatter()
    
    //
    // ModelContext for SwiftData persistence.
    // Note: We can't use @Environment(\.modelContext) in a class.
    //
    private let modelContext: ModelContext
    
    //
    // Here we create a mutable array of WorkoutReport objects.
    //
    private var workouts = [WorkoutReport]()
    
    // MARK: - Initialization and ContextReferencing
    
    //
    // An initializer performs any actions we want to be sure are done when we first create
    // an instance of this class.  In our case, we want the dateFormatter to know the date
    // format we intend for it to use, and we need to set up SwiftData persistence.
    //
    required init(modelContext: ModelContext) {
        self.modelContext = modelContext
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        loadWorkouts()
    }

    //
    // Save context just in case it's needed and then fetch the workouts again
    //
    func update() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error)")
        }

        loadWorkouts()
    }
    
    //
    // Load all workouts from SwiftData
    //
    private func loadWorkouts() {
        let descriptor = FetchDescriptor<WorkoutReport>(
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        
        do {
            workouts = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch workouts: \(error)")
            workouts = []
        }
    }
    
    // MARK: - Model access
    
    //
    // These are computed properties (read-only properties).
    //
    
    var pushupsThatCount: Int {
        var counts = [String: (count: Int, excess: Int, date: Date)]()
        
        // Build a hash table of pushup counts for each date this year that count for
        // the Pushups for Kyle campaign
        workoutReports
            .filter { dateCountsForKyle($0.date) }
            .forEach { workoutReport in
                let date = workoutReport.date
                let key = dateKey(for: date)
                
                counts[key] = (max(workoutReport.count, Constants.maxDailyPushupsForKyle),
                               max(workoutReport.count - Constants.maxDailyPushupsForKyle, 0),
                               date)
            }
        
        // Now sort the counts by month/day
        counts.keys.sorted().forEach { key in
            guard let value = counts[key] else {
                return
            }
            
            let excess = value.excess
            let date = value.date
            
            //
            // The following is pretty tricky logic.  After I petitioned, Richard said he'd be willing to
            // count pushups from the previous or subsequent day if there were extras beyond the 50 daily
            // limit.  I asked for this because I like to do three workouts a week on M/W/F, giving my
            // muscles time to recover.  But I usually do far more than 50 per day.  And I don't work out
            // on Sundays.  So I can now do 100 on Saturday to cover Sunday, or 150 on Monday to cover
            // both Sunday and Tuesday.  What's a little tricky is making sure we never double-count
            // pushups.  Richard is an accountant.  The following code needs to pass audit muster.
            // (Spoiler alert: yes, it works.)  We start by seeing if the subsequent day can use any of
            // today's excess pushups, and then move on to the previous day if we still have excess that
            // can be used.
            //
            if excess > 0 {
                let subsequentDay = date.addingTimeInterval(Constants.secondsPerDay)
                let previousDay = date.addingTimeInterval(-Constants.secondsPerDay)
                let subsequentKey = dateKey(for: subsequentDay)
                let previousKey = dateKey(for: previousDay)
                
                if dateCountsForKyle(subsequentDay) && counts[subsequentKey] == nil {
                    counts[subsequentKey] = (min(excess, Constants.maxDailyPushupsForKyle), 0, subsequentDay)
                } else if dateCountsForKyle(previousDay) && counts[previousKey] == nil {
                    counts[previousKey] = (min(excess, Constants.maxDailyPushupsForKyle), 0, previousDay)
                } else if let subsequentValue = counts[subsequentKey],
                          dateCountsForKyle(subsequentDay),
                          subsequentValue.count < Constants.maxDailyPushupsForKyle {
                    counts[subsequentKey] = (min(subsequentValue.count + excess, Constants.maxDailyPushupsForKyle), 0, subsequentDay)
                } else if let previousValue = counts[previousKey],
                          dateCountsForKyle(previousDay),
                          previousValue.count < Constants.maxDailyPushupsForKyle {
                    counts[previousKey] = (min(previousValue.count + excess, Constants.maxDailyPushupsForKyle), 0, previousDay)
                }
            }
        }
        
        // When we've moved around all the excess pushups we can move around, we just need to count
        // up the pushups for the days that count
        return counts.reduce(0) { $0 + min($1.value.count, Constants.maxDailyPushupsForKyle) }
    }
    
    var totalCount: Int {
        // Sum all the pushups for all workout reports
        workoutReports.reduce(0) { $0 + $1.count }
    }
    
    var workoutReports: [WorkoutReport] {
        workouts
    }
    
    // MARK: - User intents
    
    func append(_ workoutReport: WorkoutReport) {
        modelContext.insert(workoutReport)
        update()
    }
    
    func removeWorkoutReport(at index: Int) {
        // Ignore any index values that are out of the valid range
        if index >= 0 && index < workoutReports.count {
            let workoutToDelete = workouts[index]
            modelContext.delete(workoutToDelete)
            update()
        }
    }
    
    func update(_ count: Int, for workoutReport: WorkoutReport) {
        workoutReport.count = count
        update()
    }
    
    // MARK: - Helpers
    
    // This helper tests a given Date object to see if it counts for Kyle
    private func dateCountsForKyle(_ date: Date) -> Bool {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let currentYearComponents = Calendar.current.dateComponents([.year], from: Date())
        
        // Only proceed if we know the given date's year, month, and day,
        // and if we also know the device's current year
        guard let year = components.year, let month = components.month,
              let day = components.day, let currentYear = currentYearComponents.year else {
            // If there is a problem, we'll assume this date doesn't count
            return false
        }
        
        let dateValue = month * Constants.maxDaysPerMonth + day
        
        // Minimum is the current year's Aug. 3 and maximum is Nov. 10, so return true if
        // the given date is in the range, or false otherwise
        return dateValue >= Constants.minDateValueForKyle
        && dateValue <= Constants.maxDateValueForKyle
        && year == currentYear
    }
    
    // Compute a String suitable for the given date to use in a hash table
    private func dateKey(for date: Date) -> String {
        let components = Calendar.current.dateComponents([.month, .day], from: date)
        
        guard let month = components.month, let day = components.day else {
            return ""
        }
        
        let paddedMonth = String(format: "%02d", month)
        
        return "\(paddedMonth)-\(day)"
    }
}
