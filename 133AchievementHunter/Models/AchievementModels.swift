//
//  AchievementModels.swift
//  133AchievementHunter
//

import SwiftUI

enum AchievementRarity: String, CaseIterable, Codable {
    case common = "Common"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"

    var icon: String {
        switch self {
        case .common: return "circle"
        case .rare: return "diamond"
        case .epic: return "diamond.fill"
        case .legendary: return "star.fill"
        }
    }

    var color: Color {
        switch self {
        case .common: return .hunterComplete.opacity(0.5)
        case .rare: return .hunterRare.opacity(0.7)
        case .epic: return .hunterRare
        case .legendary: return .hunterRare
        }
    }

    var points: Int {
        switch self {
        case .common: return 10
        case .rare: return 25
        case .epic: return 50
        case .legendary: return 100
        }
    }
}

enum AchievementCategory: String, CaseIterable, Codable {
    case story = "Story"
    case combat = "Combat"
    case exploration = "Exploration"
    case collection = "Collection"
    case crafting = "Crafting"
    case multiplayer = "Multiplayer"
    case challenge = "Challenge"
    case secret = "Secret"
    case dlc = "DLC"

    var icon: String {
        switch self {
        case .story: return "book.fill"
        case .combat: return "bolt.fill"
        case .exploration: return "map.fill"
        case .collection: return "archivebox.fill"
        case .crafting: return "hammer.fill"
        case .multiplayer: return "person.2.fill"
        case .challenge: return "flag.fill"
        case .secret: return "questionmark"
        case .dlc: return "plus.circle.fill"
        }
    }
}

struct Game: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var platform: String
    var icon: String
    var totalAchievements: Int
    var completedAchievements: Int
    var totalPoints: Int
    var earnedPoints: Int
    var notes: String?
    var tags: [String]?
    var completionPercentage: Double {
        guard totalAchievements > 0 else { return 0 }
        return Double(completedAchievements) / Double(totalAchievements) * 100
    }
    var isFavorite: Bool
    let createdAt: Date
}

struct Achievement: Identifiable, Codable, Hashable {
    let id: UUID
    var gameId: UUID
    var gameName: String
    var name: String
    var description: String
    var category: AchievementCategory
    var rarity: AchievementRarity
    var points: Int
    var isUnlocked: Bool
    var unlockedDate: Date?
    var progress: Double
    var targetProgress: Int
    var currentProgress: Int
    var secret: Bool
    var notes: String?
    var tags: [String]?
    /// Local filename in app Documents (see `AchievementImageStore`)
    var imageAttachmentFileName: String?
    var isFavorite: Bool
    let createdAt: Date

    var isProgressAchievement: Bool {
        targetProgress > 1
    }

    var progressPercentage: Double {
        guard targetProgress > 0 else { return 0 }
        return min(Double(currentProgress) / Double(targetProgress), 1.0)
    }
}

struct AchievementGroup: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var gameId: UUID
    var achievementIds: [UUID]
}

struct PlannerItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var isDone: Bool
    var gameId: UUID?
    var gameName: String?
    let createdAt: Date
    var sortOrder: Int
}

struct GameGoal: Identifiable, Codable, Hashable {
    let id: UUID
    var gameId: UUID
    var gameName: String
    var targetCompletion: Int
    var currentCompletion: Int
    var targetPoints: Int
    var currentPoints: Int
    var deadline: Date?
    var isCompleted: Bool
    let createdAt: Date
}

struct UserProfile: Codable {
    var username: String
    var gamerScore: Int
    var totalGames: Int
    var totalAchievements: Int
    var totalPoints: Int
    var completionRate: Double
}
