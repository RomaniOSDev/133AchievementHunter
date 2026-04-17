//
//  StatCard.swift
//  133AchievementHunter
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var fixedWidth: CGFloat? = 140

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: color.opacity(0.45), radius: 2, y: 1)
                Text(title)
                    .foregroundColor(.gray)
                    .font(.caption)
            }

            Text(value)
                .foregroundColor(.white)
                .font(.title2)
                .bold()
                .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
        }
        .padding()
        .modifier(StatCardWidthModifier(fixedWidth: fixedWidth))
        .background(HunterDesign.ElevatedCardBackground(accent: color, cornerRadius: 14))
    }
}

private struct StatCardWidthModifier: ViewModifier {
    let fixedWidth: CGFloat?

    func body(content: Content) -> some View {
        if let fixedWidth {
            content.frame(width: fixedWidth, alignment: .leading)
        } else {
            content.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
