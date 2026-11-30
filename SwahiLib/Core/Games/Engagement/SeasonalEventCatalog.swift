//
//  SeasonalEventCatalog.swift
//  SwahiLib
//
//  Public holidays that unlock a special limited-time challenge.
//

import Foundation

struct SeasonalEventDef {
    let id: String
    let month: Int
    let day: Int
    var windowDays: Int = 1

    var titleKey: String { "event.\(id).title" }
    var descriptionKey: String { "event.\(id).description" }
}

enum SeasonalEventCatalog {
    static let holidays: [SeasonalEventDef] = [
        SeasonalEventDef(id: "new_year", month: 1, day: 1, windowDays: 3),
        SeasonalEventDef(id: "madaraka_day", month: 6, day: 1),
        SeasonalEventDef(id: "kiswahili_day", month: 7, day: 7, windowDays: 3),
        SeasonalEventDef(id: "mashujaa_day", month: 10, day: 20),
        SeasonalEventDef(id: "jamhuri_day", month: 12, day: 12),
        SeasonalEventDef(id: "christmas", month: 12, day: 25, windowDays: 3),
    ]

    static func activeHoliday(month: Int, day: Int) -> SeasonalEventDef? {
        holidays.first { $0.month == month && day >= $0.day && day < $0.day + $0.windowDays }
    }
}
