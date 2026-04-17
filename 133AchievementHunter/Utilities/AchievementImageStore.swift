//
//  AchievementImageStore.swift
//  133AchievementHunter
//

import Foundation
import UIKit

enum AchievementImageStore {
    private static let folderName = "achievement_images"

    private static var directoryURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(folderName, isDirectory: true)
    }

    static func ensureDirectory() {
        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    static func saveImage(_ data: Data) -> String? {
        ensureDirectory()
        let name = "\(UUID().uuidString).jpg"
        let url = directoryURL.appendingPathComponent(name)
        do {
            try data.write(to: url)
            return name
        } catch {
            return nil
        }
    }

    static func loadData(fileName: String?) -> Data? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let url = directoryURL.appendingPathComponent(fileName)
        return try? Data(contentsOf: url)
    }

    static func loadUIImage(fileName: String?) -> UIImage? {
        guard let data = loadData(fileName: fileName) else { return nil }
        return UIImage(data: data)
    }

    static func deleteImage(fileName: String?) {
        guard let fileName, !fileName.isEmpty else { return }
        let url = directoryURL.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: url)
    }
}
