//
//  GoalsView.swift
//  133AchievementHunter
//

import SwiftUI

struct GoalsView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @State private var showAddGoalSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                List {
                    ForEach(viewModel.goals) { goal in
                        GoalCard(goal: goal)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.deleteGoal(goal)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                if !goal.isCompleted {
                                    Button {
                                        viewModel.completeGoal(goal)
                                    } label: {
                                        Label("Complete", systemImage: "checkmark")
                                    }
                                    .tint(.hunterComplete)
                                }
                            }
                    }

                    Button {
                        showAddGoalSheet = true
                    } label: {
                        Text("Add goal")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundStyle(
                                LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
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
                            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Goals")
            .foregroundColor(.white)
            .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showAddGoalSheet) {
                AddGoalView(viewModel: viewModel)
            }
        }
    }
}
