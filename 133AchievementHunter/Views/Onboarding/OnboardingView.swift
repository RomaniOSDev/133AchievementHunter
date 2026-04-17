//
//  OnboardingView.swift
//  133AchievementHunter
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var page = 0

    var body: some View {
        ZStack {
            HunterDesign.ScreenBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    OnboardingPage(
                        icon: "gamecontroller.fill",
                        iconGradient: [.hunterRare, .hunterComplete],
                        title: "Your games, your rules",
                        text: "Add titles manually, set platforms, and keep completion in one place — no accounts, no cloud."
                    )
                    .tag(0)

                    OnboardingPage(
                        icon: "chart.bar.fill",
                        iconGradient: [.hunterComplete, .hunterRare],
                        title: "See the full picture",
                        text: "Filter by rarity, track goals, plan next steps, and watch your stats grow over time."
                    )
                    .tag(1)

                    OnboardingPage(
                        icon: "trophy.fill",
                        iconGradient: [.hunterRare, .hunterComplete],
                        title: "Ready when you are",
                        text: "Export a JSON backup anytime from Profile. Your data stays on this device."
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .tint(.hunterRare)

                VStack(spacing: 16) {
                    if page < 2 {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                page += 1
                            }
                        } label: {
                            Text("Next")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [.hunterRare, .hunterRare.opacity(0.88)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .foregroundColor(.hunterBackground)
                                .cornerRadius(14)
                                .shadow(color: .hunterRare.opacity(0.45), radius: 14, y: 6)
                        }

                        Button("Skip") {
                            hasCompletedOnboarding = true
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.gray)
                    } else {
                        Button {
                            hasCompletedOnboarding = true
                        } label: {
                            Text("Get started")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [.hunterRare, .hunterComplete.opacity(0.95)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.hunterBackground)
                                .cornerRadius(14)
                                .shadow(color: .hunterRare.opacity(0.5), radius: 16, y: 8)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .padding(.top, 8)
            }
        }
    }
}

private struct OnboardingPage: View {
    let icon: String
    let iconGradient: [Color]
    let title: String
    let text: String

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [iconGradient[0].opacity(0.35), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 200, height: 200)

                Image(systemName: icon)
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(
                            colors: iconGradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: iconGradient[0].opacity(0.45), radius: 20, y: 10)
            }

            VStack(spacing: 14) {
                Text(title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.88)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.45), radius: 2, y: 2)

                Text(text)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .lineSpacing(4)
                    .padding(.horizontal, 8)
            }

            Spacer(minLength: 40)
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
