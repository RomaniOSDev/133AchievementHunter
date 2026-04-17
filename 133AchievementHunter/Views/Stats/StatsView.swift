//
//  StatsView.swift
//  133AchievementHunter
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Statistics")
                            .hunterScreenHeading()
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(
                                title: "GamerScore",
                                value: "\(viewModel.userProfile.gamerScore)",
                                icon: "trophy.fill",
                                color: .hunterRare,
                                fixedWidth: nil
                            )

                            StatCard(
                                title: "Achievements",
                                value: "\(viewModel.totalAchievements)/\(viewModel.totalAllAchievements)",
                                icon: "star.fill",
                                color: .hunterComplete,
                                fixedWidth: nil
                            )

                            StatCard(
                                title: "Games",
                                value: "\(viewModel.games.count)",
                                icon: "gamecontroller.fill",
                                color: .hunterRare,
                                fixedWidth: nil
                            )

                            StatCard(
                                title: "Completion",
                                value: String(format: "%.1f%%", viewModel.completionRate),
                                icon: "chart.line.uptrend.xyaxis",
                                color: .hunterComplete,
                                fixedWidth: nil
                            )
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Rarity breakdown")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.white.opacity(0.85)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 1, y: 1)

                            ForEach(viewModel.completionByRarity) { item in
                                HStack {
                                    Image(systemName: item.icon)
                                        .foregroundColor(item.color)
                                        .frame(width: 30)

                                    Text(item.name)
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(item.completed)/\(item.total)")
                                        .foregroundColor(item.color)
                                        .bold()

                                    ProgressView(value: item.total > 0 ? Double(item.completed) / Double(item.total) : 0)
                                        .tint(item.color)
                                        .frame(width: 80, height: 4)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .background(HunterDesign.SectionPanelBackground(accent: .hunterRare))
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Categories")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.white.opacity(0.85)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 1, y: 1)

                            ForEach(viewModel.completionByCategory) { item in
                                HStack {
                                    Image(systemName: item.icon)
                                        .foregroundColor(.hunterRare)
                                        .frame(width: 30)

                                    Text(item.name)
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(item.completed)/\(item.total)")
                                        .foregroundColor(.hunterComplete)
                                        .bold()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .background(HunterDesign.SectionPanelBackground(accent: .hunterComplete))
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Progress by month")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.white.opacity(0.85)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 1, y: 1)

                            if viewModel.monthlyProgress.isEmpty {
                                Text("Unlock achievements to see monthly points.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            } else {
                                Chart {
                                    ForEach(viewModel.monthlyProgress) { data in
                                        BarMark(
                                            x: .value("Month", data.month),
                                            y: .value("Points", data.points)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.hunterComplete, .hunterRare.opacity(0.85)],
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                    }
                                }
                                .frame(height: 150)
                                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                            }
                        }
                        .padding()
                        .background(HunterDesign.SectionPanelBackground(accent: .hunterRare))
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarHidden(true)
        }
    }
}
