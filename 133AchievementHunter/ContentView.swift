//
//  ContentView.swift
//  133AchievementHunter
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = AchievementHunterViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView(viewModel: viewModel)
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
        .onChange(of: hasCompletedOnboarding) { completed in
            if completed {
                viewModel.loadFromUserDefaults()
            }
        }
        .onAppear {
            if hasCompletedOnboarding {
                viewModel.loadFromUserDefaults()
            }
        }
    }
}

#Preview {
    ContentView()
}
