//
//  AddGameView.swift
//  133AchievementHunter
//

import SwiftUI

struct AddGameView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var platform = "PC"
    @State private var icon = "🎮"
    @State private var totalAchievements = 10
    @State private var totalPoints = 500
    @State private var isFavorite = false
    @State private var notes = ""
    @State private var tagsRaw = ""

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                Form {
                    Section {
                        TextField("Game name", text: $name)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        Picker("Platform", selection: $platform) {
                            Text("PlayStation").tag("PlayStation")
                            Text("Xbox").tag("Xbox")
                            Text("PC").tag("PC")
                            Text("Nintendo").tag("Nintendo")
                            Text("Mobile").tag("Mobile")
                        }
                        .tint(.hunterRare)

                        TextField("Icon (emoji)", text: $icon)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        HStack {
                            Text("Total achievements")
                            Spacer()
                            Stepper("\(totalAchievements)", value: $totalAchievements, in: 0 ... 500)
                                .foregroundColor(.hunterRare)
                        }

                        HStack {
                            Text("Total points")
                            Spacer()
                            Stepper("\(totalPoints)", value: $totalPoints, in: 0 ... 5000, step: 50)
                                .foregroundColor(.hunterRare)
                        }
                    } header: {
                        Text("Stats")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        TextField("Notes", text: $notes, axis: .vertical)
                            .lineLimit(2 ... 6)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        TextField("Tags (comma-separated)", text: $tagsRaw)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                    } header: {
                        Text("Notes & tags")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        Toggle("Add to favorites", isOn: $isFavorite)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("New game")
            .navigationBarTitleDisplayMode(.inline)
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
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let tagList = parseTags(from: tagsRaw)
        let game = Game(
            id: UUID(),
            name: trimmed,
            platform: platform,
            icon: icon.isEmpty ? "🎮" : icon,
            totalAchievements: totalAchievements,
            completedAchievements: 0,
            totalPoints: totalPoints,
            earnedPoints: 0,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes,
            tags: tagList.isEmpty ? nil : tagList,
            isFavorite: isFavorite,
            createdAt: Date()
        )
        viewModel.addGame(game)
        dismiss()
    }
}
