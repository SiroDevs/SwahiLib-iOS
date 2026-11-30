//
//  TimeKeys.swift
//  SwahiLib
//
//  Calendar keys (day, ISO-style week, month) used to scope challenges and statistics.
//

import Foundation

protocol EngagementClock {
    func now() -> Date
    var calendar: Calendar { get }
}

struct SystemEngagementClock: EngagementClock {
    func now() -> Date { Date() }
    var calendar: Calendar { Calendar.current }
}

enum TimeKeys {
    static func millis(_ date: Date) -> Int {
        Int(date.timeIntervalSince1970 * 1000)
    }

    static func nowMillis(_ clock: EngagementClock) -> Int {
        millis(clock.now())
    }

    static func format(_ date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func today(_ clock: EngagementClock) -> String {
        format(clock.now(), calendar: clock.calendar)
    }

    static func daysAgoKey(_ days: Int, _ clock: EngagementClock) -> String {
        let date = clock.calendar.date(byAdding: .day, value: -days, to: clock.now()) ?? clock.now()
        return format(date, calendar: clock.calendar)
    }

    static func weekKey(_ clock: EngagementClock) -> String {
        var calendar = clock.calendar
        calendar.firstWeekday = 2
        calendar.minimumDaysInFirstWeek = 4
        let parts = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: clock.now())
        return String(format: "%d-W%02d", parts.yearForWeekOfYear ?? 0, parts.weekOfYear ?? 0)
    }

    static func monthKey(_ clock: EngagementClock) -> String {
        let parts = clock.calendar.dateComponents([.year, .month], from: clock.now())
        return String(format: "%d-%02d", parts.year ?? 0, parts.month ?? 0)
    }

    static func endOfDay(_ clock: EngagementClock) -> Int {
        endOfDay(containing: clock.now(), clock)
    }

    static func endOfWeek(_ clock: EngagementClock) -> Int {
        let weekday = clock.calendar.component(.weekday, from: clock.now())
        let daysUntilSunday = (8 - weekday) % 7
        let sunday = clock.calendar.date(byAdding: .day, value: daysUntilSunday, to: clock.now()) ?? clock.now()
        return endOfDay(containing: sunday, clock)
    }

    static func endOfMonth(_ clock: EngagementClock) -> Int {
        let calendar = clock.calendar
        let lastDay = calendar.range(of: .day, in: .month, for: clock.now())?.upperBound ?? 29
        var parts = calendar.dateComponents([.year, .month], from: clock.now())
        parts.day = lastDay - 1
        let date = calendar.date(from: parts) ?? clock.now()
        return endOfDay(containing: date, clock)
    }

    private static func endOfDay(containing date: Date, _ clock: EngagementClock) -> Int {
        let start = clock.calendar.startOfDay(for: date)
        let nextStart = clock.calendar.date(byAdding: .day, value: 1, to: start) ?? date
        return millis(nextStart) - 1
    }
}
