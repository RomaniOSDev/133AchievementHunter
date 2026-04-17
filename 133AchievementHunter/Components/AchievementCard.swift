//
//  AchievementCard.swift
//  133AchievementHunter
//

import SwiftUI

struct AchievementCard: View {
    let achievement: Achievement

    private var accent: Color {
        achievement.isUnlocked ? .hunterComplete : achievement.rarity.color
    }

    var body: some View {
        HStack {
            if let ui = AchievementImageStore.loadUIImage(fileName: achievement.imageAttachmentFileName) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 44, height: 44)
                    .clipped()
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            } else {
                Image(systemName: achievement.rarity.icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [achievement.rarity.color, achievement.rarity.color.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .font(.title2)
                    .shadow(color: achievement.rarity.color.opacity(0.45), radius: 3, y: 1)
            }

            VStack(alignment: .leading) {
                Text(achievement.name)
                    .font(.headline)
                    .foregroundColor(achievement.isUnlocked ? .white : .gray)
                    .strikethrough(!achievement.isUnlocked)

                Text(achievement.gameName)
                    .font(.caption)
                    .foregroundColor(.gray)

                TagChipsRow(tags: achievement.tags ?? [])

                if achievement.isProgressAchievement {
                    ProgressView(value: achievement.progressPercentage)
                        .tint(achievement.rarity.color)
                        .frame(width: 150, height: 4)

                    Text("\(achievement.currentProgress)/\(achievement.targetProgress)")
                        .font(.caption2)
                        .foregroundColor(achievement.rarity.color)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text("+\(achievement.points)")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                achievement.isUnlocked ? .hunterComplete : .hunterRare,
                                achievement.isUnlocked ? .hunterComplete.opacity(0.8) : .hunterRare.opacity(0.85)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.35), radius: 1, y: 1)

                if achievement.isUnlocked, let date = achievement.unlockedDate {
                    Text(formattedShortDate(date))
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(HunterDesign.ElevatedCardBackground(accent: accent, cornerRadius: 14))
    }
}
