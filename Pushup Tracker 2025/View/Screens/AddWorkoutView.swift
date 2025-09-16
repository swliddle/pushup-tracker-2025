//
//  AddWorkoutView.swift
//  Pushup Tracker 2025
//
//  Created by Steve Liddle on 10/26/21.
//

import SwiftUI

struct AddWorkoutView: View {

    var pushupViewModel: PushupViewModel

    @State private var numberOfPushups = "50"
    @State private var date = Date()

    var onDismiss: () -> ()

    var body: some View {
        NavigationView {
            Form {
                HStack {
                    Text("Number of Push-Ups")
                        .layoutPriority(1)
                    TextField("Number of Push-Ups", text: $numberOfPushups)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numbersAndPunctuation)
                }
                DatePicker(selection: $date,
                           displayedComponents: .date) {
                    Text("Date")
                }
            }
            .navigationBarTitle("Add Workout", displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                onDismiss()
            }) {
                Text("Cancel")
            }, trailing: Button(action: {
                saveWorkout()
                onDismiss()
            }, label: {
                Text("Save")
            }))
        }
    }

    private func saveWorkout() {
        let number = numberOfPushups.trimmingCharacters(in: .whitespacesAndNewlines)

        if let pushupCount = Int(number) {
            if pushupCount > 0 {
                pushupViewModel.append(WorkoutReport(count: pushupCount, date: date))
            }
        }
    }
}

//struct AddWorkoutView_Previews: PreviewProvider {
//    static var previews: some View {
//        AddWorkoutView()
//    }
//}
