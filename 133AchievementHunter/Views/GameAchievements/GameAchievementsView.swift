//
//  GameAchievementsView.swift
//  133AchievementHunter
//

import SwiftUI

struct GameAchievementsView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    let gameId: UUID
    var showCloseButton: Bool = true
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAchievement: Achievement?
    @State private var showAddAchievementSheet = false
    @State private var showEditGameSheet = false
    @State private var showCompareSheet = false
    @State private var newGroupName = ""

    private var game: Game? {
        viewModel.games.first { $0.id == gameId }
    }

    var body: some View {
        Group {
            if let game {
                ZStack {
                    HunterDesign.ScreenBackground()
                        .ignoresSafeArea()

                    VStack(spacing: 0) {
                        header(game)

                        searchAndSortRow

                        groupSection(game)

                        filterRow
                            .padding(.vertical, 8)

                        List {
                            ForEach(viewModel.filteredGameAchievements) { achievement in
                                AchievementDetailCard(achievement: achievement)
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedAchievement = achievement
                                    }
                                    .swipeActions {
                                        Button {
                                            viewModel.toggleAchievement(achievement)
                                        } label: {
                                            Label(
                                                achievement.isUnlocked ? "Lock" : "Unlock",
                                                systemImage: "checkmark"
                                            )
                                        }
                                        .tint(.hunterComplete)

                                        Button(role: .destructive) {
                                            viewModel.deleteAchievement(achievement)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }

                            Button {
                                showAddAchievementSheet = true
                            } label: {
                                Text("Add achievement")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundStyle(
                                        LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.hunterComplete.opacity(0.2), Color.black.opacity(0.4)],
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
                .navigationTitle(game.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .toolbar {
                    if showCloseButton {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") {
                                dismiss()
                            }
                            .foregroundColor(.hunterRare)
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button {
                                showCompareSheet = true
                            } label: {
                                Label("Compare games", systemImage: "arrow.left.arrow.right")
                            }
                            Button {
                                showEditGameSheet = true
                            } label: {
                                Label("Edit game", systemImage: "pencil")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundColor(.hunterRare)
                        }
                    }
                }
                .onAppear {
                    viewModel.selectedGame = game
                    viewModel.selectedFilter = nil
                    viewModel.selectedRarity = nil
                    viewModel.selectedCategory = nil
                }
                .sheet(item: $selectedAchievement) { achievement in
                    AchievementEditorSheet(viewModel: viewModel, achievement: achievement)
                }
                .sheet(isPresented: $showAddAchievementSheet) {
                    AddAchievementView(viewModel: viewModel, game: game)
                }
                .sheet(isPresented: $showEditGameSheet) {
                    EditGameView(viewModel: viewModel, gameId: gameId)
                }
                .sheet(isPresented: $showCompareSheet) {
                    CompareGamesView(viewModel: viewModel, preselectedGameId: gameId)
                }
            } else {
                Text("Game not found")
                    .foregroundColor(.gray)
            }
        }
    }

    private func header(_ game: Game) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(game.icon)
                    .font(.largeTitle)

                VStack(alignment: .leading) {
                    Text(game.name)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)

                    Text("\(game.completedAchievements)/\(game.totalAchievements) achievements")
                        .font(.caption)
                        .foregroundColor(.hunterComplete)
                }

                Spacer()

                Text(String(format: "%.1f%%", game.completionPercentage))
                    .font(.title2)
                    .bold()
                    .foregroundColor(.hunterRare)
            }

            if let n = game.notes, !n.isEmpty {
                Text(n)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            TagChipsRow(tags: game.tags ?? [])

            ProgressView(value: game.completionPercentage / 100)
                .tint(.hunterComplete)
                .background(Color.hunterComplete.opacity(0.2))
                .frame(height: 8)
                .scaleEffect(y: 2)
        }
        .padding()
        .background(HunterDesign.SectionPanelBackground(accent: .hunterComplete))
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var searchAndSortRow: some View {
        HStack(spacing: 8) {
            TextField("Search achievements…", text: $viewModel.achievementSearchText)
                .textFieldStyle(.plain)
                .foregroundColor(.white)
                .tint(.hunterRare)
                .hunterSearchFieldChrome()

            Menu {
                Picker("Sort", selection: $viewModel.achievementSort) {
                    ForEach(AchievementSortOption.allCases, id: \.self) { opt in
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
    }

    private func groupSection(_ game: Game) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Groups")
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal)

            HStack {
                TextField("New group name", text: $newGroupName)
                    .textFieldStyle(.plain)
                    .foregroundColor(.white)
                    .tint(.hunterRare)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.hunterComplete.opacity(0.14), Color.black.opacity(0.38)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.hunterComplete.opacity(0.35), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)

                Button("Add") {
                    viewModel.addAchievementGroup(name: newGroupName, gameId: game.id)
                    newGroupName = ""
                }
                .foregroundColor(.hunterRare)
                .disabled(newGroupName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    FilterChip(
                        title: "All groups",
                        isSelected: viewModel.selectedAchievementGroupId == nil,
                        color: .hunterRare
                    )
                    .onTapGesture { viewModel.selectedAchievementGroupId = nil }

                    ForEach(viewModel.groups(for: game.id)) { g in
                        FilterChip(
                            title: g.name,
                            isSelected: viewModel.selectedAchievementGroupId == g.id,
                            color: .hunterComplete
                        )
                        .onTapGesture { viewModel.selectedAchievementGroupId = g.id }
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.deleteAchievementGroup(g)
                            } label: {
                                Label("Delete group", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.bottom, 4)
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                FilterChip(title: "All", isSelected: viewModel.selectedFilter == nil, color: .hunterRare)
                    .onTapGesture { viewModel.selectedFilter = nil }

                FilterChip(title: "Unlocked", isSelected: viewModel.selectedFilter == .unlocked, color: .hunterComplete)
                    .onTapGesture { viewModel.selectedFilter = .unlocked }

                FilterChip(title: "Locked", isSelected: viewModel.selectedFilter == .locked, color: .hunterRare)
                    .onTapGesture { viewModel.selectedFilter = .locked }

                Menu {
                    ForEach(AchievementRarity.allCases, id: \.self) { rarity in
                        Button(rarity.rawValue) {
                            viewModel.selectedRarity = rarity
                        }
                    }
                    Button("All rarities") {
                        viewModel.selectedRarity = nil
                    }
                } label: {
                    FilterChip(
                        title: viewModel.selectedRarity?.rawValue ?? "Rarity",
                        isSelected: viewModel.selectedRarity != nil,
                        color: .hunterRare
                    )
                }

                Menu {
                    ForEach(AchievementCategory.allCases, id: \.self) { category in
                        Button(category.rawValue) {
                            viewModel.selectedCategory = category
                        }
                    }
                    Button("All categories") {
                        viewModel.selectedCategory = nil
                    }
                } label: {
                    FilterChip(
                        title: viewModel.selectedCategory?.rawValue ?? "Category",
                        isSelected: viewModel.selectedCategory != nil,
                        color: .hunterRare
                    )
                }
            }
        }
        .padding(.horizontal)
    }
}
