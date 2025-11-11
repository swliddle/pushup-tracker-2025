//
//  WorkoutReport.swift
//  Pushup Tracker
//
//  Created by Steve Liddle on 11/11/21.
//

import Foundation
import SwiftData

//
// A WorkoutReport is a daily count of pushups done.
// Now persisted using SwiftData.
//
@Model
class WorkoutReport: Identifiable, Dated {

    // MARK: - Properties

    var id: String
    var count: Int
    var date: Date

    // MARK: - Initialization

    init(count: Int, date: Date) {
        self.id = UUID().uuidString
        self.count = count
        self.date = date
    }
}

//
// It is an idiomatic Swift technique to add non-core helper methods (or, as in
// this case, equivalently, computed vars) via an extension.  Here we're adding
// a dateString computed var to format a workout report's date the way we want it.
//
extension WorkoutReport {
    var dateString: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        return dateFormatter.string(from: date)
    }
}
