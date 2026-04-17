//
//  HomeView.swift
//  133AchievementHunter
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @Binding var selectedTab: Int

    @State private var selectedGame: Game?
    @State private var selectedAchievement: Achievement?
    @State private var showAddGameSheet = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5 ..< 12: return "Good morning"
        case 12 ..< 17: return "Good afternoon"
        case 17 ..< 22: return "Good evening"
        default: return "Good night"
        }
    }

    private var homeGames: [Game] {
        viewModel.games.sorted { a, b in
            if a.isFavorite != b.isFavorite { return a.isFavorite && !b.isFavorite }
            if a.completionPercentage != b.completionPercentage {
                return a.completionPercentage > b.completionPercentage
            }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        heroSection

                        quickActionsRow

                        statsSection

                        gamesSection

                        recentSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedGame) { game in
                NavigationStack {
                    GameAchievementsView(viewModel: viewModel, gameId: game.id)
                }
            }
            .sheet(item: $selectedAchievement) { achievement in
                AchievementEditorSheet(viewModel: viewModel, achievement: achievement)
            }
            .sheet(isPresented: $showAddGameSheet) {
                AddGameView(viewModel: viewModel)
            }
        }
    }

    private var heroSection: some View {
        HStack(alignment: .center, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundColor(.hunterRare.opacity(0.95))

                Text(viewModel.userProfile.username)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text("Your hall of fame — track every unlock.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HomeCompletionRing(progressPercent: viewModel.completionRate)
                .frame(width: 108, height: 108)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.hunterComplete.opacity(0.12),
                            Color.hunterRare.opacity(0.08),
                            Color.black.opacity(0.15)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.hunterRare.opacity(0.5), .hunterComplete.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.45), radius: 24, x: 0, y: 14)
        .padding(.top, 8)
    }

    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            Button {
                showAddGameSheet = true
            } label: {
                Label("Add game", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [.hunterRare, .hunterRare.opacity(0.88)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.hunterBackground)
                    .cornerRadius(14)
                    .shadow(color: .hunterRare.opacity(0.5), radius: 14, y: 6)
            }

            Button {
                selectedTab = 1
            } label: {
                Label("Library", systemImage: "square.grid.2x2.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(
                        LinearGradient(colors: [.hunterComplete, .hunterComplete.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.hunterComplete.opacity(0.22), Color.black.opacity(0.45)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.hunterComplete.opacity(0.45), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.4), radius: 12, y: 6)
            }

            Button {
                selectedTab = 4
            } label: {
                Image(systemName: "checklist")
                    .font(.title3)
                    .frame(width: 52, height: 52)
                    .foregroundStyle(
                        LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.hunterComplete.opacity(0.18), Color.black.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.hunterRare.opacity(0.45), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.4), radius: 10, y: 5)
            }
        }
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("At a glance")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    statPill(
                        title: "GamerScore",
                        value: "\(viewModel.userProfile.gamerScore)",
                        icon: "trophy.fill",
                        accent: .hunterRare
                    )
                    statPill(
                        title: "Unlocked",
                        value: "\(viewModel.totalAchievements)/\(viewModel.totalAllAchievements)",
                        icon: "star.fill",
                        accent: .hunterComplete
                    )
                    statPill(
                        title: "Platinum",
                        value: "\(viewModel.completedGamesCount)",
                        icon: "checkmark.seal.fill",
                        accent: .hunterRare
                    )
                    statPill(
                        title: "Games",
                        value: "\(viewModel.games.count)",
                        icon: "gamecontroller.fill",
                        accent: .hunterComplete
                    )
                }
            }
        }
    }

    private func statPill(title: String, value: String, icon: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(accent)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Text(value)
                .font(.system(.title3, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .padding(16)
        .frame(width: 152, alignment: .leading)
        .background(HunterDesign.ElevatedCardBackground(accent: accent, cornerRadius: 16))
    }

    private var gamesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("Your games")
                Spacer()
                Button("See all") {
                    selectedTab = 1
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.hunterRare)
            }

            if homeGames.isEmpty {
                emptyGamesCallout
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(homeGames) { game in
                            GameCard(game: game)
                                .onTapGesture {
                                    selectedGame = game
                                }
                                .contextMenu {
                                    Button {
                                        viewModel.toggleFavoriteGame(game)
                                    } label: {
                                        Label(
                                            game.isFavorite ? "Remove from favorites" : "Add to favorites",
                                            systemImage: "star"
                                        )
                                    }
                                    Button(role: .destructive) {
                                        viewModel.deleteGame(game)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }

                        addGameTile
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var addGameTile: some View {
        Button {
            showAddGameSheet = true
        } label: {
            VStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.hunterRare)
                Text("Add")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
            }
            .frame(width: 140, height: 160)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.hunterComplete.opacity(0.12), Color.black.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        Color.hunterRare.opacity(0.45),
                        style: StrokeStyle(lineWidth: 2, dash: [8, 6])
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
        }
    }

    private var emptyGamesCallout: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray.and.arrow.down.fill")
                .font(.system(size: 40))
                .foregroundColor(.hunterRare.opacity(0.8))
            Text("No games yet")
                .font(.headline)
                .foregroundColor(.white)
            Text("Add a title and start logging achievements.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            Button {
                showAddGameSheet = true
            } label: {
                Text("Add your first game")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.hunterRare, .hunterRare.opacity(0.88)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.hunterBackground)
                    .cornerRadius(12)
                    .shadow(color: .hunterRare.opacity(0.45), radius: 10, y: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(HunterDesign.SectionPanelBackground(accent: .hunterComplete))
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Recent unlocks")

            if viewModel.recentAchievements.isEmpty {
                Text("Unlock achievements to see them here — newest first.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.vertical, 8)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.recentAchievements) { achievement in
                        AchievementCard(achievement: achievement)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedAchievement = achievement
                            }
                            .contextMenu {
                                Button {
                                    viewModel.toggleAchievement(achievement)
                                } label: {
                                    Label(
                                        achievement.isUnlocked ? "Lock" : "Unlock",
                                        systemImage: "checkmark.circle"
                                    )
                                }
                                Button(role: .destructive) {
                                    viewModel.deleteAchievement(achievement)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .hunterSectionHeading()
    }
}

#Preview {
    HomeView(viewModel: AchievementHunterViewModel(), selectedTab: .constant(0))
}
