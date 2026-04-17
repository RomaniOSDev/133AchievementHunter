//
//  TagParsing.swift
//  133AchievementHunter
//

import Foundation

func parseTags(from raw: String) -> [String] {
    raw
        .split(whereSeparator: { $0 == "," || $0 == ";" })
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
}

func tagsString(_ tags: [String]?) -> String {
    (tags ?? []).joined(separator: ", ")
}
