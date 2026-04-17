//
//  MainTabView.swift
//  133AchievementHunter
//

import SwiftUI

struct MainTabView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            GamesView(viewModel: viewModel)
                .tabItem {
                    Label("Games", systemImage: "gamecontroller.fill")
                }
                .tag(1)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(2)

            GoalsView(viewModel: viewModel)
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
                .tag(3)

            PlannerView(viewModel: viewModel)
                .tabItem {
                    Label("Planner", systemImage: "checklist")
                }
                .tag(4)

            ProfileView(viewModel: viewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(5)
        }
        .tint(.hunterRare)
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
    }
}
