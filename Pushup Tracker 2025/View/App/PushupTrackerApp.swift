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
    var body: some Scene {
        WindowGroup {
            PushupTrackerView()
                .modelContainer(for: PushupWorkout.self)
        }
    }
}
