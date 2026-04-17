//
//  PlannerView.swift
//  133AchievementHunter
//

import SwiftUI

struct PlannerView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @State private var newTitle = ""
    @State private var selectedGameId: UUID?

    private var sortedItems: [PlannerItem] {
        viewModel.plannerItems.sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Next steps — quick checklist without deadlines.")
                            .font(.caption)
                            .foregroundColor(.gray)

                        TextField("New item…", text: $newTitle)
                            .textFieldStyle(.plain)
                            .foregroundColor(.white)
                            .tint(.hunterRare)
                            .hunterSearchFieldChrome()

                        Picker("Link to game (optional)", selection: $selectedGameId) {
                            Text("None").tag(nil as UUID?)
                            ForEach(viewModel.games) { g in
                                Text("\(g.icon) \(g.name)").tag(Optional(g.id))
                            }
                        }
                        .tint(.hunterRare)

                        Button {
                            let g = viewModel.games.first { $0.id == selectedGameId }
                            viewModel.addPlannerItem(
                                title: newTitle,
                                gameId: selectedGameId,
                                gameName: g?.name
                            )
                            newTitle = ""
                        } label: {
                            Text("Add")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    LinearGradient(
                                        colors: [.hunterRare, .hunterRare.opacity(0.85)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .foregroundColor(.hunterBackground)
                                .cornerRadius(12)
                                .shadow(color: .hunterRare.opacity(0.45), radius: 10, y: 5)
                        }
                        .disabled(newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding()
                    .background(HunterDesign.SectionPanelBackground(accent: .hunterRare))
                    .padding(.horizontal)
                    .padding(.top, 8)

                    List {
                        ForEach(sortedItems) { item in
                            HStack(alignment: .top) {
                                Button {
                                    viewModel.togglePlannerItem(item)
                                } label: {
                                    Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: item.isDone ? [.hunterComplete, .hunterComplete.opacity(0.8)] : [.gray, .gray.opacity(0.7)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .font(.title3)
                                        .shadow(color: item.isDone ? .hunterComplete.opacity(0.4) : .clear, radius: 4, y: 2)
                                }
                                .buttonStyle(.plain)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title)
                                        .foregroundColor(.white)
                                        .strikethrough(item.isDone)

                                    if let gn = item.gameName {
                                        Text(gn)
                                            .font(.caption2)
                                            .foregroundStyle(
                                                LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                                            )
                                    }
                                }
                                Spacer()
                            }
                            .padding(12)
                            .background(HunterDesign.ElevatedCardBackground(accent: .hunterComplete, cornerRadius: 12))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.deletePlannerItem(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Planner")
            .foregroundColor(.white)
            .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
