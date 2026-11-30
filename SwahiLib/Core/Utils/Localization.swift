//
//  Localization.swift
//  SwahiLib
//
//  Helpers for looking up strings in the String Catalog (English is the default language).
//

import Foundation

// Looks up a localized string by its key.
func localized(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

// Looks up a localized format string and fills in its arguments.
func localizedFormat(_ key: String, _ arguments: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), arguments: arguments)
}
