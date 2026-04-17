//
//  HomeCompletionRing.swift
//  133AchievementHunter
//

import SwiftUI

struct HomeCompletionRing: View {
    var progressPercent: Double
    var lineWidth: CGFloat = 11

    private var clamped: CGFloat {
        CGFloat(min(max(progressPercent, 0), 100) / 100)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.hunterComplete.opacity(0.18), lineWidth: lineWidth)
                .shadow(color: .black.opacity(0.35), radius: 6, y: 3)

            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    LinearGradient(
                        colors: [.hunterRare, .hunterComplete],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: clamped)
                .shadow(color: .hunterRare.opacity(0.45), radius: 8, y: 2)

            VStack(spacing: 2) {
                Text("\(Int(progressPercent.rounded()))%")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, Color.white.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
                Text("Overall")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
    }
}
