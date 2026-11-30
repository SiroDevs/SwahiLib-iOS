//
//  DefinitionText.swift
//  SwahiLib
//
//  Extracts the short meaning shown as a clue from a word's stored meaning text.
//

import Foundation

enum DefinitionText {
    // Strips escape characters and tidies commas in a raw meaning string.
    static func cleanMeaning(_ meaning: String?) -> String {
        (meaning ?? "")
            .replacingOccurrences(of: "\\", with: "")
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: ",", with: ", ")
            .replacingOccurrences(of: "  ", with: " ")
    }

    // Takes the first meaning (before any "|" and example ":") or the fallback when it is empty.
    static func firstMeaning(meaning: String?, fallback: String?) -> String? {
        let firstEntry = cleanMeaning(meaning).components(separatedBy: "|").first ?? ""
        let primary = firstEntry.components(separatedBy: ":").first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !primary.isEmpty { return primary }

        let trimmedFallback = fallback?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedFallback.isEmpty ? nil : trimmedFallback
    }
}

extension Word {
    var definitionText: String? {
        DefinitionText.firstMeaning(meaning: meaning, fallback: english)
    }
}

extension Proverb {
    var definitionText: String? {
        DefinitionText.firstMeaning(meaning: meaning, fallback: nil)
    }
}
