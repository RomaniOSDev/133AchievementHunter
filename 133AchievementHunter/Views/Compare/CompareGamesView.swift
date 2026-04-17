//
//  CompareGamesView.swift
//  133AchievementHunter
//

import SwiftUI

struct CompareGamesView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    var preselectedGameId: UUID?
    @Environment(\.dismiss) private var dismiss

    @State private var leftId: UUID?
    @State private var rightId: UUID?

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Pick two games to compare progress and rarity mix.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .padding(.horizontal)

                        gamePicker(title: "Game A", selection: $leftId)
                        gamePicker(title: "Game B", selection: $rightId)

                        if let a = game(for: leftId), let b = game(for: rightId) {
                            comparisonTable(a, b)
                        } else {
                            Text("Select both games.")
                                .foregroundColor(.gray)
                                .padding()
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.hunterRare)
                }
            }
            .onAppear {
                if leftId == nil, let pre = preselectedGameId {
                    leftId = pre
                }
                if leftId == nil, let first = viewModel.games.first?.id {
                    leftId = first
                }
                if rightId == nil, let second = viewModel.games.dropFirst().first?.id {
                    rightId = second
                }
            }
        }
    }

    private func game(for id: UUID?) -> Game? {
        guard let id else { return nil }
        return viewModel.games.first { $0.id == id }
    }

    private func gamePicker(title: String, selection: Binding<UUID?>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal)

            Picker(title, selection: selection) {
                Text("—").tag(nil as UUID?)
                ForEach(viewModel.games) { g in
                    Text("\(g.icon) \(g.name)").tag(Optional(g.id))
                }
            }
            .pickerStyle(.menu)
            .tint(.hunterRare)
            .padding(.horizontal)
        }
    }

    private func comparisonTable(_ a: Game, _ b: Game) -> some View {
        let achA = viewModel.achievements.filter { $0.gameId == a.id }
        let achB = viewModel.achievements.filter { $0.gameId == b.id }

        return VStack(alignment: .leading, spacing: 16) {
            column(title: a.name, icon: a.icon, game: a, achievements: achA)
            column(title: b.name, icon: b.icon, game: b, achievements: achB)
        }
        .padding(.horizontal)
    }

    private func column(title: String, icon: String, game: Game, achievements: [Achievement]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(icon).font(.title)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)
            }

            row("Completion", "\(String(format: "%.1f", game.completionPercentage))%")
            row("Progress", "\(game.completedAchievements)/\(game.totalAchievements)")
            row("Points", "\(game.earnedPoints)/\(game.totalPoints)")

            Text("Rarity")
                .font(.caption)
                .foregroundColor(.hunterRare)
                .padding(.top, 4)

            ForEach(AchievementRarity.allCases, id: \.self) { r in
                let n = achievements.filter { $0.rarity == r }.count
                if n > 0 {
                    HStack {
                        Image(systemName: r.icon)
                            .foregroundColor(r.color)
                        Text(r.rawValue)
                            .foregroundColor(.white)
                            .font(.caption)
                        Spacer()
                        Text("\(n)")
                            .foregroundColor(.hunterComplete)
                            .font(.caption)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(HunterDesign.ElevatedCardBackground(accent: .hunterComplete, cornerRadius: 16))
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k)
                .font(.caption)
                .foregroundColor(.gray)
            Spacer()
            Text(v)
                .font(.caption)
                .foregroundColor(.white)
        }
    }
}
