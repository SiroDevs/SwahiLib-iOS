//
//  AchievementIcons.swift
//  SwahiLib
//
//  Maps an achievement's icon key to an SF Symbol.
//

import Foundation

enum AchievementIcons {
    static func symbol(for iconKey: String) -> String {
        switch iconKey {
            case "footprints": return "figure.walk"
            case "flame": return "flame.fill"
            case "trophy": return "trophy.fill"
            case "crown": return "rosette"
            case "book": return "book.fill"
            case "target": return "scope"
            case "medal": return "medal.fill"
            case "puzzle": return "puzzlepiece.fill"
            case "grid": return "square.grid.3x3.fill"
            case "pencil": return "pencil"
            case "scroll": return "doc.text.fill"
            default: return "star.fill"
        }
    }
}
