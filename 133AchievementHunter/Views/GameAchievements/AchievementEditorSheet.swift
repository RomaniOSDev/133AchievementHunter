//
//  AchievementEditorSheet.swift
//  133AchievementHunter
//

import PhotosUI
import SwiftUI

struct AchievementEditorSheet: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    let achievement: Achievement
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var descriptionText: String
    @State private var category: AchievementCategory
    @State private var rarity: AchievementRarity
    @State private var points: Int
    @State private var isUnlocked: Bool
    @State private var targetProgress: Int
    @State private var currentProgress: Int
    @State private var secret: Bool
    @State private var notes: String
    @State private var tagsRaw: String
    @State private var selectedGroupId: UUID?
    @State private var photoItem: PhotosPickerItem?
    @State private var pendingImageData: Data?
    @State private var removeImage: Bool

    init(viewModel: AchievementHunterViewModel, achievement: Achievement) {
        self.viewModel = viewModel
        self.achievement = achievement
        _name = State(initialValue: achievement.name)
        _descriptionText = State(initialValue: achievement.description)
        _category = State(initialValue: achievement.category)
        _rarity = State(initialValue: achievement.rarity)
        _points = State(initialValue: achievement.points)
        _isUnlocked = State(initialValue: achievement.isUnlocked)
        _targetProgress = State(initialValue: achievement.targetProgress)
        _currentProgress = State(initialValue: achievement.currentProgress)
        _secret = State(initialValue: achievement.secret)
        _notes = State(initialValue: achievement.notes ?? "")
        _tagsRaw = State(initialValue: tagsString(achievement.tags))
        _selectedGroupId = State(initialValue: nil)
        _photoItem = State(initialValue: nil)
        _pendingImageData = State(initialValue: nil)
        _removeImage = State(initialValue: false)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                Form {
                    Section {
                        if let ui = AchievementImageStore.loadUIImage(fileName: achievement.imageAttachmentFileName), !removeImage, pendingImageData == nil {
                            Image(uiImage: ui)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 120)
                                .cornerRadius(8)

                            Button(role: .destructive) {
                                removeImage = true
                            } label: {
                                Text("Remove screenshot")
                            }
                        }

                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Text("Replace screenshot…")
                                .foregroundColor(.hunterRare)
                        }
                        .onChange(of: photoItem) { newItem in
                            Task {
                                guard let newItem,
                                      let data = try? await newItem.loadTransferable(type: Data.self) else { return }
                                pendingImageData = data
                                removeImage = false
                            }
                        }

                        if pendingImageData != nil {
                            Text("New image selected")
                                .font(.caption)
                                .foregroundColor(.hunterComplete)
                        }

                        TextField("Name", text: $name)
                            .foregroundColor(.white)
                            .tint(.hunterRare)

                        TextField("Description", text: $descriptionText, axis: .vertical)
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
                        Picker("Group", selection: $selectedGroupId) {
                            Text("None").tag(nil as UUID?)
                            ForEach(viewModel.groups(for: achievement.gameId)) { g in
                                Text(g.name).tag(Optional(g.id))
                            }
                        }
                        .tint(.hunterRare)
                    } header: {
                        Text("Group")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))

                    Section {
                        Stepper("Target: \(targetProgress)", value: $targetProgress, in: 1 ... 99_999)
                            .foregroundColor(.hunterRare)

                        Stepper("Current: \(currentProgress)", value: $currentProgress, in: 0 ... 99_999)
                            .foregroundColor(.hunterRare)
                    } header: {
                        Text("Progress")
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
            .navigationTitle("Edit")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                selectedGroupId = viewModel.achievementGroups.first(where: {
                    $0.gameId == achievement.gameId && $0.achievementIds.contains(achievement.id)
                })?.id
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
        guard !trimmed.isEmpty else { return }

        var updated = achievement
        updated.name = trimmed
        updated.description = descriptionText
        updated.category = category
        updated.rarity = rarity
        updated.points = points
        updated.isUnlocked = isUnlocked
        updated.unlockedDate = isUnlocked ? (achievement.unlockedDate ?? Date()) : nil
        updated.targetProgress = targetProgress
        updated.currentProgress = currentProgress
        updated.progress = targetProgress > 0 ? min(Double(currentProgress) / Double(targetProgress), 1.0) : 0
        updated.secret = secret
        updated.notes = notes.isEmpty ? nil : notes
        let tagList = parseTags(from: tagsRaw)
        updated.tags = tagList.isEmpty ? nil : tagList

        if removeImage {
            AchievementImageStore.deleteImage(fileName: achievement.imageAttachmentFileName)
            updated.imageAttachmentFileName = nil
        }

        if let data = pendingImageData {
            AchievementImageStore.deleteImage(fileName: achievement.imageAttachmentFileName)
            updated.imageAttachmentFileName = AchievementImageStore.saveImage(data)
        }

        viewModel.updateAchievement(updated)
        viewModel.setAchievementGroup(updated, groupId: selectedGroupId)
        dismiss()
    }
}
