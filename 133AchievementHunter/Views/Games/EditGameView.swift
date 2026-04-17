//
//  EditGameView.swift
//  133AchievementHunter
//

import SwiftUI

struct EditGameView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    let gameId: UUID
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
                            .lineLimit(3 ... 8)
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
                        Toggle("Favorite", isOn: $isFavorite)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("Edit game")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                guard let g = viewModel.games.first(where: { $0.id == gameId }) else { return }
                name = g.name
                platform = g.platform
                icon = g.icon
                totalAchievements = g.totalAchievements
                totalPoints = g.totalPoints
                isFavorite = g.isFavorite
                notes = g.notes ?? ""
                tagsRaw = tagsString(g.tags)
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
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              var g = viewModel.games.first(where: { $0.id == gameId }) else { return }

        g.name = trimmed
        g.platform = platform
        g.icon = icon.isEmpty ? "🎮" : icon
        g.totalAchievements = totalAchievements
        g.totalPoints = totalPoints
        g.isFavorite = isFavorite
        g.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
        let tags = parseTags(from: tagsRaw)
        g.tags = tags.isEmpty ? nil : tags

        viewModel.updateGame(g)
        dismiss()
    }
}
