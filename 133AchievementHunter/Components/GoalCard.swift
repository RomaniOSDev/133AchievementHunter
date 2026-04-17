//
//  GoalCard.swift
//  133AchievementHunter
//

import SwiftUI

struct GoalCard: View {
    let goal: GameGoal

    private var accent: Color {
        goal.isCompleted ? .hunterComplete : .hunterRare
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.gameName)
                    .font(.headline)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 1, y: 1)

                Spacer()

                if goal.isCompleted {
                    Text("Done!")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.hunterComplete.opacity(0.45), Color.hunterComplete.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .foregroundColor(.hunterComplete)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.hunterComplete.opacity(0.5), lineWidth: 1)
                        )
                        .shadow(color: .hunterComplete.opacity(0.35), radius: 4, y: 2)
                }
            }

            HStack {
                Text("Completion:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("\(goal.currentCompletion)/\(goal.targetCompletion)%")
                    .font(.caption)
                    .foregroundColor(.hunterRare)

                Spacer()

                ProgressView(value: Double(goal.currentCompletion) / Double(max(goal.targetCompletion, 1)))
                    .tint(.hunterRare)
                    .frame(width: 100, height: 4)
            }

            HStack {
                Text("Points:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("\(goal.currentPoints)/\(goal.targetPoints)")
                    .font(.caption)
                    .foregroundColor(.hunterComplete)

                Spacer()

                ProgressView(value: Double(goal.currentPoints) / Double(max(goal.targetPoints, 1)))
                    .tint(.hunterComplete)
                    .frame(width: 100, height: 4)
            }

            if let deadline = goal.deadline {
                Text("by \(formattedShortDate(deadline))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(HunterDesign.ElevatedCardBackground(accent: accent, cornerRadius: 14))
    }
}
