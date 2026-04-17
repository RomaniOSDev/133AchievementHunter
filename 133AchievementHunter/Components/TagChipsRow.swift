//
//  TagChipsRow.swift
//  133AchievementHunter
//

import SwiftUI

struct TagChipsRow: View {
    let tags: [String]

    var body: some View {
        if tags.isEmpty {
            EmptyView()
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(tags.enumerated()), id: \.offset) { _, tag in
                        Text(tag)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.hunterRare.opacity(0.28), Color.hunterRare.opacity(0.12)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .foregroundColor(.hunterRare)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.hunterRare.opacity(0.45), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
                    }
                }
            }
        }
    }
}
