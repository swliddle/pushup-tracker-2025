//
//  WorkoutReport.swift
//  Pushup Tracker
//
//  Created by Steve Liddle on 11/11/21.
//

import Foundation

//
// A WorkoutReport is a daily count of pushups done.
//
struct WorkoutReport: Identifiable {

    // MARK: - Properties

    var id: String
    var count: Int
    var date: String

    // MARK: - Initialization

    init(count: Int, date: Date) {
        id = UUID().uuidString
        self.count = count
        self.date = date.ISO8601Format()
    }
}

//
// It is an idiomatic Swift technique to add non-core helper methods (or, as in
// this case, equivalently, computed vars) via an extension.  Here we're adding
// a dateString computed var to format a workout report's date the way we want it.
//
extension WorkoutReport {
    var dateString: String {
        let databaseFormatter = ISO8601DateFormatter()

        if let dateObject = databaseFormatter.date(from: date) {
            let dateFormatter = DateFormatter()

            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .none

            return dateFormatter.string(from: dateObject)
        }

        return "unknown date"
    }
}
