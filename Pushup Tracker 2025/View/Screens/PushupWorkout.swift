//
//  PushupWorkout.swift
//  Pushup Tracker 2025
//
//  Created for SwiftData integration.
//

import Foundation
import SwiftData

@Model
final class PushupWorkout: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var count: Int
    var date: Date

    init(count: Int, date: Date) {
        self.count = count
        self.date = date
    }
}
