//
//  GameRandom.swift
//  SwahiLib
//
//  A seedable random generator so a saved game can rebuild exactly the same content.
//

import Foundation

struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64

    init(seed: Int) {
        state = UInt64(bitPattern: Int64(seed))
    }

    static func newSeed() -> Int {
        Int.random(in: Int.min...Int.max)
    }

    // SplitMix64: small, fast and well distributed.
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

extension Array {
    // Shuffles until the order differs from the original (gives up after a few tries for uniform input).
    func shuffledDifferent(using generator: inout SeededRandom, from original: [Element]) -> [Element] where Element: Equatable {
        var result = shuffled(using: &generator)
        var attempts = 0
        while result == original && count > 1 && attempts < 20 {
            result = shuffled(using: &generator)
            attempts += 1
        }
        return result
    }
}
