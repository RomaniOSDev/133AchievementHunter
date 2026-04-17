//
//  AddGoalView.swift
//  133AchievementHunter
//

import SwiftUI

struct AddGoalView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedGameId: UUID?
    @State private var targetCompletion = 100
    @State private var targetPoints = 1000
    @State private var deadline: Date = Date().addingTimeInterval(86400 * 30)
    @State private var hasDeadline = true

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                Form {
                    Section {
                        Picker("Game", selection: $selectedGameId) {
                            Text("Select game").tag(nil as UUID?)
                            ForEach(viewModel.games) { game in
                                Text(game.name).tag(Optional(game.id))
                            }
                        }
                        .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        Stepper("Target completion: \(targetCompletion)%", value: $targetCompletion, in: 1 ... 100)
                            .foregroundColor(.hunterRare)

                        Stepper("Target points: \(targetPoints)", value: $targetPoints, in: 1 ... 99_999, step: 50)
                            .foregroundColor(.hunterRare)

                        Toggle("Deadline", isOn: $hasDeadline)
                            .tint(.hunterRare)

                        if hasDeadline {
                            DatePicker("Date", selection: $deadline, displayedComponents: .date)
                                .tint(.hunterRare)
                        }
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("New goal")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if selectedGameId == nil {
                    selectedGameId = viewModel.games.first?.id
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.hunterRare)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundColor(.hunterBackground)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.hunterRare)
                    .cornerRadius(8)
                }
            }
        }
    }

    private func save() {
        guard let id = selectedGameId, let game = viewModel.games.first(where: { $0.id == id }) else { return }

        let goal = GameGoal(
            id: UUID(),
            gameId: game.id,
            gameName: game.name,
            targetCompletion: targetCompletion,
            currentCompletion: min(100, Int(game.completionPercentage.rounded())),
            targetPoints: targetPoints,
            currentPoints: game.earnedPoints,
            deadline: hasDeadline ? deadline : nil,
            isCompleted: false,
            createdAt: Date()
        )
        viewModel.addGoal(goal)
        dismiss()
    }
}
