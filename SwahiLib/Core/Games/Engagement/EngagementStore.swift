//
//  EngagementStore.swift
//  SwahiLib
//
//  Persists the engagement state as one JSON file. Every read and write goes
//  through this actor, so game results can never interleave or corrupt each other.
//

import Foundation

actor EngagementStore {
    private var state: EngagementState
    private let fileURL: URL

    init(fileURL: URL = EngagementStore.defaultFileURL()) {
        self.fileURL = fileURL
        self.state = EngagementStore.load(from: fileURL)
    }

    static func defaultFileURL() -> URL {
        let baseDirectory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseDirectory
            .appendingPathComponent("ChemshaBongo", isDirectory: true)
            .appendingPathComponent("engagement.json")
    }

    // Reads from the state without changing it.
    func read<Result>(_ body: (EngagementState) -> Result) -> Result {
        body(state)
    }

    // Applies an atomic change to the state and saves it.
    func mutate<Result>(_ body: (inout EngagementState) -> Result) -> Result {
        let result = body(&state)
        persist()
        return result
    }

    // Erases all progress, streaks, challenges, achievements and statistics.
    func reset() {
        state = EngagementState()
        persist()
    }

    private static func load(from url: URL) -> EngagementState {
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(EngagementState.self, from: data) else {
            return EngagementState()
        }
        return decoded
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(state)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("❌ Failed to save engagement state: \(error.localizedDescription)")
        }
    }
}
