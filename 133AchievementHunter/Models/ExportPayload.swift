//
//  ExportPayload.swift
//  133AchievementHunter
//

import Foundation

struct ExportPayload: Codable {
    static let currentVersion = 1

    var version: Int
    var games: [Game]
    var achievements: [Achievement]
    var goals: [GameGoal]
    var achievementGroups: [AchievementGroup]
    var plannerItems: [PlannerItem]
    var userProfile: UserProfile
    /// Achievement id (uuid string) → image bytes as Base64
    var achievementImagesBase64: [String: String]
}
