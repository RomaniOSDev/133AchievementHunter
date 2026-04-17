//
//  AchievementHunterViewModel.swift
//  133AchievementHunter
//

import Combine
import Foundation
import SwiftUI

enum GamesSortOption: String, CaseIterable {
    case nameAZ = "Name A–Z"
    case completionHigh = "Completion %"
    case platform = "Platform"
    case recent = "Recent"
}

enum AchievementSortOption: String, CaseIterable {
    case unlockedFirst = "Unlocked first"
    case nameAZ = "Name A–Z"
    case pointsHigh = "Points (high)"
    case pointsLow = "Points (low)"
    case dateUnlocked = "Unlock date"
    case rarity = "Rarity"
}

@MainActor
final class AchievementHunterViewModel: ObservableObject {
    @Published var games: [Game] = []
    @Published var achievements: [Achievement] = []
    @Published var goals: [GameGoal] = []
    @Published var achievementGroups: [AchievementGroup] = []
    @Published var plannerItems: [PlannerItem] = []
    @Published var userProfile = UserProfile(
        username: "Player",
        gamerScore: 0,
        totalGames: 0,
        totalAchievements: 0,
        totalPoints: 0,
        completionRate: 0
    )

    @Published var selectedGame: Game?
    @Published var selectedFilter: AchievementFilter?
    @Published var selectedRarity: AchievementRarity?
    @Published var selectedCategory: AchievementCategory?
    @Published var selectedAchievementGroupId: UUID?

    @Published var gamesSearchText: String = ""
    @Published var gamesSort: GamesSortOption = .nameAZ

    @Published var achievementSearchText: String = ""
    @Published var achievementSort: AchievementSortOption = .unlockedFirst

    enum AchievementFilter {
        case unlocked
        case locked
    }

    var totalAchievements: Int {
        achievements.filter(\.isUnlocked).count
    }

    var totalAllAchievements: Int {
        achievements.count
    }

    var totalPoints: Int {
        achievements.filter(\.isUnlocked).reduce(0) { $0 + $1.points }
    }

    var completedGamesCount: Int {
        games.filter { $0.completionPercentage >= 100 }.count
    }

    var completionRate: Double {
        guard totalAllAchievements > 0 else { return 0 }
        return Double(totalAchievements) / Double(totalAllAchievements) * 100
    }

    var recentAchievements: [Achievement] {
        Array(
            achievements
                .filter(\.isUnlocked)
                .sorted { ($0.unlockedDate ?? Date()) > ($1.unlockedDate ?? Date()) }
                .prefix(10)
        )
    }

    var displayedGames: [Game] {
        var g = games
        let q = gamesSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            let lower = q.lowercased()
            g = g.filter { game in
                game.name.lowercased().contains(lower)
                    || game.platform.lowercased().contains(lower)
                    || (game.notes ?? "").lowercased().contains(lower)
                    || (game.tags ?? []).contains { $0.lowercased().contains(lower) }
            }
        }
        switch gamesSort {
        case .nameAZ:
            g.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .completionHigh:
            g.sort { $0.completionPercentage > $1.completionPercentage }
        case .platform:
            g.sort {
                if $0.platform != $1.platform { return $0.platform < $1.platform }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        case .recent:
            g.sort { $0.createdAt > $1.createdAt }
        }
        return g
    }

    var filteredGameAchievements: [Achievement] {
        guard let game = selectedGame else { return [] }

        var result = achievements.filter { $0.gameId == game.id }

        switch selectedFilter {
        case .unlocked:
            result = result.filter(\.isUnlocked)
        case .locked:
            result = result.filter { !$0.isUnlocked }
        case nil:
            break
        }

        if let rarity = selectedRarity {
            result = result.filter { $0.rarity == rarity }
        }

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        if let gid = selectedAchievementGroupId,
           let group = achievementGroups.first(where: { $0.id == gid }) {
            result = result.filter { group.achievementIds.contains($0.id) }
        }

        let search = achievementSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !search.isEmpty {
            let lower = search.lowercased()
            result = result.filter { a in
                a.name.lowercased().contains(lower)
                    || a.description.lowercased().contains(lower)
                    || (a.tags ?? []).contains { $0.lowercased().contains(lower) }
            }
        }

        switch achievementSort {
        case .unlockedFirst:
            result.sort {
                if $0.isUnlocked != $1.isUnlocked { return $0.isUnlocked && !$1.isUnlocked }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        case .nameAZ:
            result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .pointsHigh:
            result.sort { $0.points > $1.points }
        case .pointsLow:
            result.sort { $0.points < $1.points }
        case .dateUnlocked:
            result.sort {
                let d0 = $0.unlockedDate ?? .distantPast
                let d1 = $1.unlockedDate ?? .distantPast
                return d0 > d1
            }
        case .rarity:
            result.sort {
                let r0 = Self.rarityRank($0.rarity)
                let r1 = Self.rarityRank($1.rarity)
                if r0 != r1 { return r0 < r1 }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        }

        return result
    }

    private static func rarityRank(_ r: AchievementRarity) -> Int {
        switch r {
        case .legendary: return 0
        case .epic: return 1
        case .rare: return 2
        case .common: return 3
        }
    }

    func groups(for gameId: UUID) -> [AchievementGroup] {
        achievementGroups.filter { $0.gameId == gameId }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func addAchievementGroup(name: String, gameId: UUID) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let g = AchievementGroup(id: UUID(), name: trimmed, gameId: gameId, achievementIds: [])
        achievementGroups.append(g)
        saveToUserDefaults()
    }

    func deleteAchievementGroup(_ group: AchievementGroup) {
        achievementGroups.removeAll { $0.id == group.id }
        if selectedAchievementGroupId == group.id {
            selectedAchievementGroupId = nil
        }
        saveToUserDefaults()
    }

    func setAchievementGroup(_ achievement: Achievement, groupId: UUID?) {
        for i in achievementGroups.indices where achievementGroups[i].gameId == achievement.gameId {
            achievementGroups[i].achievementIds.removeAll { $0 == achievement.id }
        }
        if let gid = groupId,
           let idx = achievementGroups.firstIndex(where: { $0.id == gid && $0.gameId == achievement.gameId }) {
            if !achievementGroups[idx].achievementIds.contains(achievement.id) {
                achievementGroups[idx].achievementIds.append(achievement.id)
            }
        }
        saveToUserDefaults()
    }

    func addPlannerItem(title: String, gameId: UUID?, gameName: String?) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let order = (plannerItems.map(\.sortOrder).max() ?? -1) + 1
        let item = PlannerItem(
            id: UUID(),
            title: trimmed,
            isDone: false,
            gameId: gameId,
            gameName: gameName,
            createdAt: Date(),
            sortOrder: order
        )
        plannerItems.append(item)
        saveToUserDefaults()
    }

    func togglePlannerItem(_ item: PlannerItem) {
        if let i = plannerItems.firstIndex(where: { $0.id == item.id }) {
            plannerItems[i].isDone.toggle()
            saveToUserDefaults()
        }
    }

    func deletePlannerItem(_ item: PlannerItem) {
        plannerItems.removeAll { $0.id == item.id }
        saveToUserDefaults()
    }

    func exportPayload() -> ExportPayload {
        var map: [String: String] = [:]
        for a in achievements {
            if let fn = a.imageAttachmentFileName,
               let data = AchievementImageStore.loadData(fileName: fn) {
                map[a.id.uuidString] = data.base64EncodedString()
            }
        }
        return ExportPayload(
            version: ExportPayload.currentVersion,
            games: games,
            achievements: achievements,
            goals: goals,
            achievementGroups: achievementGroups,
            plannerItems: plannerItems,
            userProfile: userProfile,
            achievementImagesBase64: map
        )
    }

    func importPayload(_ payload: ExportPayload) {
        games = payload.games
        achievements = payload.achievements
        goals = payload.goals
        achievementGroups = payload.achievementGroups
        plannerItems = payload.plannerItems
        userProfile = payload.userProfile

        for i in achievements.indices {
            achievements[i].imageAttachmentFileName = nil
        }

        for (idStr, b64) in payload.achievementImagesBase64 {
            guard let id = UUID(uuidString: idStr),
                  let data = Data(base64Encoded: b64),
                  let fn = AchievementImageStore.saveImage(data),
                  let idx = achievements.firstIndex(where: { $0.id == id }) else { continue }
            achievements[idx].imageAttachmentFileName = fn
        }

        selectedGame = nil
        selectedAchievementGroupId = nil
        updateProfile()
        saveToUserDefaults()
    }

    struct CompletionByRarity: Identifiable {
        let id: String
        let name: String
        let icon: String
        let color: Color
        let total: Int
        let completed: Int
    }

    var completionByRarity: [CompletionByRarity] {
        AchievementRarity.allCases.map { rarity in
            let rarityAchievements = achievements.filter { $0.rarity == rarity }
            let completed = rarityAchievements.filter(\.isUnlocked).count
            return CompletionByRarity(
                id: rarity.rawValue,
                name: rarity.rawValue,
                icon: rarity.icon,
                color: rarity.color,
                total: rarityAchievements.count,
                completed: completed
            )
        }
        .filter { $0.total > 0 }
    }

    struct CompletionByCategory: Identifiable {
        let id: String
        let name: String
        let icon: String
        let total: Int
        let completed: Int
    }

    var completionByCategory: [CompletionByCategory] {
        AchievementCategory.allCases.map { category in
            let categoryAchievements = achievements.filter { $0.category == category }
            let completed = categoryAchievements.filter(\.isUnlocked).count
            return CompletionByCategory(
                id: category.rawValue,
                name: category.rawValue,
                icon: category.icon,
                total: categoryAchievements.count,
                completed: completed
            )
        }
        .filter { $0.total > 0 }
    }

    struct MonthlyProgress: Identifiable {
        var id: String { monthKey }
        let monthKey: String
        let month: String
        let points: Int
    }

    var monthlyProgress: [MonthlyProgress] {
        let calendar = Calendar.current
        let unlockedAchievements = achievements.filter { $0.isUnlocked && $0.unlockedDate != nil }
        let grouped = Dictionary(grouping: unlockedAchievements) { achievement -> Date in
            let components = calendar.dateComponents([.year, .month], from: achievement.unlockedDate!)
            return calendar.date(from: components) ?? Date()
        }

        return grouped.map { date, achievements in
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            let monthLabel = formatter.string(from: date)
            let year = calendar.component(.year, from: date)
            let month = calendar.component(.month, from: date)
            let key = "\(year)-\(month)"
            let points = achievements.reduce(0) { $0 + $1.points }
            return MonthlyProgress(monthKey: key, month: monthLabel, points: points)
        }
        .sorted { $0.monthKey < $1.monthKey }
    }

    func addGame(_ game: Game) {
        games.append(game)
        updateProfile()
        saveToUserDefaults()
    }

    func updateGame(_ game: Game) {
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index] = game
            updateProfile()
            saveToUserDefaults()
        }
    }

    func deleteGame(_ game: Game) {
        let gameAchievements = achievements.filter { $0.gameId == game.id }
        for a in gameAchievements {
            AchievementImageStore.deleteImage(fileName: a.imageAttachmentFileName)
        }
        games.removeAll { $0.id == game.id }
        achievements.removeAll { $0.gameId == game.id }
        goals.removeAll { $0.gameId == game.id }
        achievementGroups.removeAll { $0.gameId == game.id }
        plannerItems.removeAll { $0.gameId == game.id }
        if selectedGame?.id == game.id {
            selectedGame = nil
        }
        updateProfile()
        saveToUserDefaults()
    }

    func toggleFavoriteGame(_ game: Game) {
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func addAchievement(_ achievement: Achievement) {
        achievements.append(achievement)
        updateGameStats(for: achievement.gameId)
        updateProfile()
        saveToUserDefaults()
    }

    func updateAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index] = achievement
            updateGameStats(for: achievement.gameId)
            updateProfile()
            saveToUserDefaults()
        }
    }

    func deleteAchievement(_ achievement: Achievement) {
        AchievementImageStore.deleteImage(fileName: achievement.imageAttachmentFileName)
        achievements.removeAll { $0.id == achievement.id }
        for i in achievementGroups.indices {
            achievementGroups[i].achievementIds.removeAll { $0 == achievement.id }
        }
        updateGameStats(for: achievement.gameId)
        updateProfile()
        saveToUserDefaults()
    }

    func toggleAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index].isUnlocked.toggle()
            if achievements[index].isUnlocked {
                achievements[index].unlockedDate = Date()
            } else {
                achievements[index].unlockedDate = nil
            }
            updateGameStats(for: achievement.gameId)
            updateProfile()
            saveToUserDefaults()
        }
    }

    private func updateGameStats(for gameId: UUID) {
        let gameAchievements = achievements.filter { $0.gameId == gameId }
        let completed = gameAchievements.filter(\.isUnlocked).count
        let earnedPoints = gameAchievements.filter(\.isUnlocked).reduce(0) { $0 + $1.points }

        if let index = games.firstIndex(where: { $0.id == gameId }) {
            games[index].completedAchievements = completed
            games[index].earnedPoints = earnedPoints
            syncGoals(for: gameId)
        }

        saveToUserDefaults()
    }

    private func syncGoals(for gameId: UUID) {
        guard let game = games.first(where: { $0.id == gameId }) else { return }
        for i in goals.indices where goals[i].gameId == gameId && !goals[i].isCompleted {
            goals[i].currentCompletion = min(100, Int(game.completionPercentage.rounded()))
            goals[i].currentPoints = game.earnedPoints
        }
    }

    private func updateProfile() {
        userProfile.totalGames = games.count
        userProfile.totalAchievements = totalAchievements
        userProfile.totalPoints = totalPoints
        userProfile.gamerScore = totalPoints
        userProfile.completionRate = completionRate
        saveToUserDefaults()
    }

    func addGoal(_ goal: GameGoal) {
        goals.append(goal)
        saveToUserDefaults()
    }

    func deleteGoal(_ goal: GameGoal) {
        goals.removeAll { $0.id == goal.id }
        saveToUserDefaults()
    }

    func completeGoal(_ goal: GameGoal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index].isCompleted = true
            saveToUserDefaults()
        }
    }

    func updateProfile(username: String) {
        userProfile.username = username
        saveToUserDefaults()
    }

    private let gamesKey = "achievementhunter_games"
    private let achievementsKey = "achievementhunter_achievements"
    private let goalsKey = "achievementhunter_goals"
    private let profileKey = "achievementhunter_profile"
    private let groupsKey = "achievementhunter_groups"
    private let plannerKey = "achievementhunter_planner"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(games) {
            UserDefaults.standard.set(encoded, forKey: gamesKey)
        }
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementsKey)
        }
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
        if let encoded = try? JSONEncoder().encode(userProfile) {
            UserDefaults.standard.set(encoded, forKey: profileKey)
        }
        if let encoded = try? JSONEncoder().encode(achievementGroups) {
            UserDefaults.standard.set(encoded, forKey: groupsKey)
        }
        if let encoded = try? JSONEncoder().encode(plannerItems) {
            UserDefaults.standard.set(encoded, forKey: plannerKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: gamesKey),
           let decoded = try? JSONDecoder().decode([Game].self, from: data) {
            games = decoded
        }

        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }

        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([GameGoal].self, from: data) {
            goals = decoded
        }

        if let data = UserDefaults.standard.data(forKey: profileKey),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            userProfile = decoded
        }

        if let data = UserDefaults.standard.data(forKey: groupsKey),
           let decoded = try? JSONDecoder().decode([AchievementGroup].self, from: data) {
            achievementGroups = decoded
        }

        if let data = UserDefaults.standard.data(forKey: plannerKey),
           let decoded = try? JSONDecoder().decode([PlannerItem].self, from: data) {
            plannerItems = decoded
        }

        if games.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let game1 = Game(
            id: UUID(),
            name: "The Witcher 3",
            platform: "PC",
            icon: "🐺",
            totalAchievements: 52,
            completedAchievements: 35,
            totalPoints: 1000,
            earnedPoints: 650,
            notes: "Platinum run in progress.",
            tags: ["RPG", "Open world"],
            isFavorite: true,
            createdAt: Date()
        )

        let game2 = Game(
            id: UUID(),
            name: "Cyberpunk 2077",
            platform: "PC",
            icon: "🤖",
            totalAchievements: 44,
            completedAchievements: 28,
            totalPoints: 1000,
            earnedPoints: 500,
            notes: nil,
            tags: ["Sci-fi"],
            isFavorite: false,
            createdAt: Date()
        )

        games = [game1, game2]

        let achievement1 = Achievement(
            id: UUID(),
            gameId: game1.id,
            gameName: game1.name,
            name: "Professional Witcher",
            description: "Complete all side quests",
            category: .story,
            rarity: .legendary,
            points: 100,
            isUnlocked: true,
            unlockedDate: Date().addingTimeInterval(-86400),
            progress: 1.0,
            targetProgress: 1,
            currentProgress: 1,
            secret: false,
            notes: nil,
            tags: ["story"],
            imageAttachmentFileName: nil,
            isFavorite: true,
            createdAt: Date()
        )

        let achievement2 = Achievement(
            id: UUID(),
            gameId: game1.id,
            gameName: game1.name,
            name: "Sword Master",
            description: "Kill 100 enemies",
            category: .combat,
            rarity: .rare,
            points: 25,
            isUnlocked: false,
            unlockedDate: nil,
            progress: 0.65,
            targetProgress: 100,
            currentProgress: 65,
            secret: false,
            notes: nil,
            tags: ["combat"],
            imageAttachmentFileName: nil,
            isFavorite: false,
            createdAt: Date()
        )

        achievements = [achievement1, achievement2]

        let goal = GameGoal(
            id: UUID(),
            gameId: game1.id,
            gameName: game1.name,
            targetCompletion: 100,
            currentCompletion: 67,
            targetPoints: 1000,
            currentPoints: 650,
            deadline: Date().addingTimeInterval(86400 * 30),
            isCompleted: false,
            createdAt: Date()
        )

        goals = [goal]

        userProfile = UserProfile(
            username: "Achiever",
            gamerScore: 650,
            totalGames: 2,
            totalAchievements: 1,
            totalPoints: 650,
            completionRate: (1.0 / 2.0) * 100
        )

        saveToUserDefaults()
    }
}
