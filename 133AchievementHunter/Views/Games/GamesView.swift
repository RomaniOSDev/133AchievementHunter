//
//  GamesView.swift
//  133AchievementHunter
//

import SwiftUI

struct GamesView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @State private var showAddGameSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        TextField("Search games…", text: $viewModel.gamesSearchText)
                            .textFieldStyle(.plain)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                            .hunterSearchFieldChrome()

                        Menu {
                            Picker("Sort", selection: $viewModel.gamesSort) {
                                ForEach(GamesSortOption.allCases, id: \.self) { opt in
                                    Text(opt.rawValue).tag(opt)
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down.circle.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .shadow(color: .hunterRare.opacity(0.45), radius: 6, y: 3)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    List {
                        ForEach(viewModel.displayedGames) { game in
                            NavigationLink {
                                GameAchievementsView(viewModel: viewModel, gameId: game.id, showCloseButton: false)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(game.icon)
                                        .font(.title)
                                        .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(game.name)
                                            .foregroundColor(.white)
                                            .font(.headline)
                                        Text("\(game.platform) · \(game.completedAchievements)/\(game.totalAchievements)")
                                            .font(.caption)
                                            .foregroundColor(.hunterComplete)
                                        TagChipsRow(tags: game.tags ?? [])
                                    }
                                    Spacer()
                                    if game.isFavorite {
                                        Image(systemName: "star.fill")
                                            .foregroundStyle(
                                                LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                                            )
                                            .shadow(color: .hunterRare.opacity(0.5), radius: 4, y: 2)
                                    }
                                }
                                .padding(12)
                                .background(HunterDesign.ElevatedCardBackground(accent: game.isFavorite ? .hunterRare : .hunterComplete, cornerRadius: 14))
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions {
                                Button {
                                    viewModel.toggleFavoriteGame(game)
                                } label: {
                                    Label(
                                        game.isFavorite ? "Unfavorite" : "Favorite",
                                        systemImage: "star"
                                    )
                                }
                                .tint(.hunterRare)

                                Button(role: .destructive) {
                                    viewModel.deleteGame(game)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }

                        Button {
                            showAddGameSheet = true
                        } label: {
                            Label("Add game", systemImage: "plus.circle.fill")
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                                )
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.hunterComplete.opacity(0.2), Color.black.opacity(0.35)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(Color.hunterRare.opacity(0.45), lineWidth: 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 10, y: 5)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Games")
            .foregroundColor(.white)
            .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddGameSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(
                                LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .shadow(color: .hunterRare.opacity(0.4), radius: 4, y: 2)
                    }
                }
            }
            .sheet(isPresented: $showAddGameSheet) {
                AddGameView(viewModel: viewModel)
            }
        }
    }
}
