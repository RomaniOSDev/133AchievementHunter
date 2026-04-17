//
//  HunterDesign.swift
//  133AchievementHunter
//

import SwiftUI

enum HunterDesign {
    static let deepTop = Color(red: 0.13, green: 0.15, blue: 0.26)
    static let deepMid = Color.hunterBackground
    static let deepBottom = Color(red: 0.09, green: 0.11, blue: 0.2)

    struct ScreenBackground: View {
        var body: some View {
            ZStack {
                LinearGradient(
                    colors: [deepTop, deepMid, deepBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                LinearGradient(
                    colors: [Color.hunterRare.opacity(0.09), Color.clear, Color.hunterComplete.opacity(0.07)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color.hunterRare.opacity(0.1), Color.clear],
                    center: .topTrailing,
                    startRadius: 20,
                    endRadius: 520
                )
                RadialGradient(
                    colors: [Color.hunterComplete.opacity(0.06), Color.clear],
                    center: .bottomLeading,
                    startRadius: 40,
                    endRadius: 400
                )
            }
        }
    }

    struct ElevatedCardBackground: View {
        var accent: Color
        var cornerRadius: CGFloat = 14

        var body: some View {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            accent.opacity(0.22),
                            Color.black.opacity(0.42),
                            accent.opacity(0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [accent.opacity(0.55), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.4), radius: 16, x: 0, y: 9)
        }
    }

    struct SectionPanelBackground: View {
        var accent: Color = .hunterComplete
        var cornerRadius: CGFloat = 18

        var body: some View {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.14), Color.black.opacity(0.38), accent.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.1), Color.white.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.38), radius: 18, x: 0, y: 10)
        }
    }

}

extension View {
    func hunterScreenBackground() -> some View {
        background(HunterDesign.ScreenBackground().ignoresSafeArea())
    }

    func hunterSearchFieldChrome() -> some View {
        self
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.hunterComplete.opacity(0.18), Color.black.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.hunterRare.opacity(0.45), Color.hunterComplete.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)
    }

    func hunterScreenHeading() -> some View {
        self
            .font(.largeTitle.weight(.bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [.hunterRare, .hunterComplete],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: .black.opacity(0.55), radius: 2, y: 2)
    }

    func hunterSectionHeading() -> some View {
        self
            .font(.title3.weight(.bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [.white, Color.white.opacity(0.85)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: .black.opacity(0.45), radius: 1, y: 1)
    }
}
