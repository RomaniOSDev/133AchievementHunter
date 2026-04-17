//
//  EditProfileView.swift
//  133AchievementHunter
//

import SwiftUI

struct EditProfileView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var username: String

    init(viewModel: AchievementHunterViewModel) {
        self.viewModel = viewModel
        _username = State(initialValue: viewModel.userProfile.username)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                Form {
                    Section {
                        TextField("Username", text: $username)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                    }
                    .listRowBackground(Color.hunterComplete.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("Edit profile")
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
                        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            viewModel.updateProfile(username: trimmed)
                        }
                        dismiss()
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
}
