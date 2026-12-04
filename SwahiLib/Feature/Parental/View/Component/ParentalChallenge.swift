//
//  ParentalChallenge.swift
//  SwahiLib
//

import Foundation

// A fresh arithmetic question with the numbers spelled out in words.
struct ParentalChallenge {
    let firstNumber: Int
    let secondNumber: Int

    var answer: Int { firstNumber + secondNumber }

    var question: String {
        localizedFormat("parental.question", Self.spelledOut(firstNumber), Self.spelledOut(secondNumber))
    }

    static func random() -> ParentalChallenge {
        ParentalChallenge(firstNumber: Int.random(in: 11...19), secondNumber: Int.random(in: 11...19))
    }

    private static func spelledOut(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: number)) ?? String(number)
    }
}
