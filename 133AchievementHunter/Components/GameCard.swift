//
//  GameCard.swift
//  133AchievementHunter
//

import SwiftUI

struct GameCard: View {
    let game: Game

    private var accent: Color {
        game.isFavorite ? .hunterRare : .hunterComplete
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(game.icon)
                .font(.largeTitle)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

            Text(game.name)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
                .shadow(color: .black.opacity(0.3), radius: 1, y: 1)

            Text("\(game.completedAchievements)/\(game.totalAchievements)")
                .font(.caption)
                .foregroundColor(.hunterComplete)

            ProgressView(value: game.completionPercentage / 100)
                .tint(.hunterComplete)
                .background(Color.hunterComplete.opacity(0.25))
                .frame(height: 4)

            if game.isFavorite {
                Image(systemName: "star.fill")
                    .foregroundStyle(
                        LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                    )
                    .font(.caption)
                    .shadow(color: .hunterRare.opacity(0.5), radius: 3, y: 1)
            }
        }
        .padding()
        .frame(width: 140, height: 160)
        .background(HunterDesign.ElevatedCardBackground(accent: accent, cornerRadius: 14))
    }
}
