//
//  PushupRecordView.swift
//  Pushup Tracker 2025
//
//  Created by Stephen Liddle on 10/22/24.
//

import SwiftUI
import SwiftData

struct PushupRecordView: View {

    private struct Constants {
        static let richardCellPhone = "801-360-1066"
    }

    @SwiftDataViewModel private var pushupViewModel: PushupViewModel

    @State private var editMode: EditMode = .inactive
    @State private var showAddWorkoutModal = false
    @State private var showReportTotalModal = false

    var body: some View {
        NavigationView {
            Form {
                totalBody
                individualWorkoutsBody
            }
            .navigationBarTitle(Text("Push-Up Tracker"))
            .navigationBarItems(leading: Button(action: {
                showAddWorkoutModal = true
            }, label: {
                Image(systemName: "plus")
                    .imageScale(.large)
            }), trailing: EditButton())
            .environment(\.editMode, $editMode)
        }
        .sheet(isPresented: $showAddWorkoutModal) {
            AddWorkoutView(pushupViewModel: pushupViewModel, onDismiss: {
                showAddWorkoutModal = false
            })
        }
        .sheet(isPresented: $showReportTotalModal) {
            MessageComposeView(
                recipients: [Constants.richardCellPhone],
                body: "I've completed \(pushupViewModel.pushupsThatCount) push-ups for Kyle"
            ) { messageSent in
                showReportTotalModal = false
            }
        }
    }

    var individualWorkoutsBody: some View {
        Section(header: Text("Individual Workouts")) {
            let workoutReports = pushupViewModel.workoutReports

            if workoutReports.count > 0 {
                List {
                    ForEach(workoutReports) { workoutReport in
                        HStack {
                            Text("\(workoutReport.dateString)")
                                .layoutPriority(1)
                            Spacer()
                            EditableText(
                                text: "\(workoutReport.count)",
                                isEditing: editMode.isEditing,
                                textAlignment: .trailing
                            ) { updatedText in
                                if let count = Int(updatedText) {
                                    pushupViewModel.update(count, for: workoutReport)
                                }
                            }
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { pushupViewModel.removeWorkoutReport(at: $0) }
                    }
                }
            } else {
                Button {
                    showAddWorkoutModal = true
                } label: {
                    Label("Add your first workout", systemImage: "plus.circle")
                }
            }
        }
    }

    var totalBody: some View {
        Section {
            HStack {
                Text("Grand total push-ups:").bold()
                Spacer()
                Text("\(pushupViewModel.totalCount)")
            }
            HStack {
                Text("Push-ups that count for Kyle:").bold()
                Spacer()
                Text("\(pushupViewModel.pushupsThatCount)")
            }
            Button {
                showReportTotalModal = true
            } label: {
                Label("Report", systemImage: "square.and.arrow.up")
            }
        }
    }
}

#Preview {
    return PushupRecordView()
}
