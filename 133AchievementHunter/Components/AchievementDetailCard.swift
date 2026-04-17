//
//  AchievementDetailCard.swift
//  133AchievementHunter
//

import SwiftUI

struct AchievementDetailCard: View {
    let achievement: Achievement

    private var accent: Color {
        achievement.isUnlocked ? .hunterComplete : achievement.rarity.color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let ui = AchievementImageStore.loadUIImage(fileName: achievement.imageAttachmentFileName) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 140)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.4), radius: 10, y: 5)
            }

            HStack {
                Image(systemName: achievement.rarity.icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [achievement.rarity.color, achievement.rarity.color.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .font(.title2)
                    .shadow(color: achievement.rarity.color.opacity(0.4), radius: 3, y: 1)

                VStack(alignment: .leading) {
                    Text(achievement.name)
                        .font(.headline)
                        .foregroundColor(achievement.isUnlocked ? .white : .gray)
                        .strikethrough(!achievement.isUnlocked)

                    Text(achievement.description)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(2)

                    TagChipsRow(tags: achievement.tags ?? [])
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("+\(achievement.points)")
                        .font(.headline)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    achievement.isUnlocked ? .hunterComplete : .hunterRare,
                                    achievement.isUnlocked ? .hunterComplete.opacity(0.85) : .hunterRare.opacity(0.85)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    Text(achievement.rarity.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(achievement.rarity.color.opacity(0.25))
                        )
                        .foregroundColor(achievement.rarity.color)
                }
            }

            if achievement.isProgressAchievement {
                VStack(alignment: .leading, spacing: 2) {
                    ProgressView(value: achievement.progressPercentage)
                        .tint(achievement.rarity.color)
                        .background(Color.hunterComplete.opacity(0.22))

                    Text("Progress: \(achievement.currentProgress)/\(achievement.targetProgress)")
                        .font(.caption2)
                        .foregroundColor(achievement.rarity.color)
                }
            }

            if achievement.secret, !achievement.isUnlocked {
                Text("🔒 Hidden achievement")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(HunterDesign.ElevatedCardBackground(accent: accent, cornerRadius: 14))
    }
}
