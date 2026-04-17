//
//  AddAchievementView.swift
//  133AchievementHunter
//

import PhotosUI
import SwiftUI

struct AddAchievementView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    let game: Game
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""
    @State private var category: AchievementCategory = .story
    @State private var rarity: AchievementRarity = .common
    @State private var points = 10
    @State private var isUnlocked = false
    @State private var targetProgress = 1
    @State private var currentProgress = 0
    @State private var secret = false
    @State private var notes = ""
    @State private var tagsRaw = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var pendingImageData: Data?

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                Form {
                    Section {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            HStack {
                                Text("Screenshot")
                                    .foregroundColor(.white)
                                Spacer()
                                if pendingImageData != nil {
                                    Text("Selected")
                                        .foregroundColor(.hunterComplete)
                                } else {
                                    Text("Choose…")
                                        .foregroundColor(.hunterRare)
                                }
                            }
                        }
                        .tint(.hunterRare)
                        .onChange(of: photoItem) { newItem in
                            Task {
                                guard let newItem,
                                      let data = try? await newItem.loadTransferable(type: Data.self) else { return }
                                pendingImageData = data
                            }
                        }

                        TextField("Name", text: $name)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        TextField("Description", text: $description, axis: .vertical)
                            .lineLimit(3 ... 6)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        Picker("Category", selection: $category) {
                            ForEach(AchievementCategory.allCases, id: \.self) { c in
                                Text(c.rawValue).tag(c)
                            }
                        }
                        .tint(.hunterRare)

                        Picker("Rarity", selection: $rarity) {
                            ForEach(AchievementRarity.allCases, id: \.self) { r in
                                Text(r.rawValue).tag(r)
                            }
                        }
                        .tint(.hunterRare)

                        Stepper("Points: \(points)", value: $points, in: 1 ... 500)
                            .foregroundColor(.hunterRare)

                        Toggle("Unlocked", isOn: $isUnlocked)
                            .tint(.hunterRare)

                        Toggle("Secret", isOn: $secret)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        Stepper("Target: \(targetProgress)", value: $targetProgress, in: 1 ... 99_999)
                            .foregroundColor(.hunterRare)

                        Stepper("Current: \(currentProgress)", value: $currentProgress, in: 0 ... 99_999)
                            .foregroundColor(.hunterRare)
                    } header: {
                        Text("Progress (optional)")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        TextField("Notes", text: $notes, axis: .vertical)
                            .lineLimit(2 ... 4)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        TextField("Tags (comma-separated)", text: $tagsRaw)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("New achievement")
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

        var imageName: String?
        if let pendingImageData {
            imageName = AchievementImageStore.saveImage(pendingImageData)
        }

        let progressValue = targetProgress > 0 ? min(Double(currentProgress) / Double(targetProgress), 1.0) : 0
        let tagList = parseTags(from: tagsRaw)
        let achievement = Achievement(
            id: UUID(),
            gameId: game.id,
            gameName: game.name,
            name: trimmed,
            description: description,
            category: category,
            rarity: rarity,
            points: points,
            isUnlocked: isUnlocked,
            unlockedDate: isUnlocked ? Date() : nil,
            progress: progressValue,
            targetProgress: targetProgress,
            currentProgress: currentProgress,
            secret: secret,
            notes: notes.isEmpty ? nil : notes,
            tags: tagList.isEmpty ? nil : tagList,
            imageAttachmentFileName: imageName,
            isFavorite: false,
            createdAt: Date()
        )
        viewModel.addAchievement(achievement)
        dismiss()
    }
}
