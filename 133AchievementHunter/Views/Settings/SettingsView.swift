//
//  SettingsView.swift
//  133AchievementHunter
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var body: some View {
        ZStack {
            HunterDesign.ScreenBackground()
                .ignoresSafeArea()

            List {
                Section {
                    Button {
                        rateApp()
                    } label: {
                        Label("Rate us", systemImage: "star.fill")
                            .foregroundColor(.white)
                    }
                    .listRowBackground(rowBackground)

                    Button {
                        openPrivacyPolicy()
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundColor(.white)
                    }
                    .listRowBackground(rowBackground)

                    Button {
                        openTermsOfUse()
                    } label: {
                        Label("Terms of Use", systemImage: "doc.text.fill")
                            .foregroundColor(.white)
                    }
                    .listRowBackground(rowBackground)
                } header: {
                    Text("Support")
                        .foregroundColor(.gray)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .foregroundColor(.white)
        .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(.hunterRare)
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.hunterComplete.opacity(0.14), Color.black.opacity(0.35)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .padding(.vertical, 2)
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: AppLinks.Web.privacyPolicy) {
            UIApplication.shared.open(url)
        }
    }

    private func openTermsOfUse() {
        if let url = URL(string: AppLinks.Web.termsOfUse) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
