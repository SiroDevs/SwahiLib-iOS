//
//  GameFlow+Snapshot.swift
//  SwahiLib
//
//  Saving and restoring a game's in-progress state as JSON.
//

import Foundation

extension GameFlowViewModel {
    func decodeSnapshot<Snapshot: Decodable>(_ type: Snapshot.Type, from record: GameSessionRecord) -> Snapshot? {
        guard let data = record.snapshotJson.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    // Saves the current step so the learner can resume later; practice runs are never saved.
    func persistSnapshot<Snapshot: Encodable>(_ playing: Playing, stepIndex: Int, snapshot: Snapshot) {
        guard !playing.practice else { return }
        Task { await storeSnapshot(playing, stepIndex: stepIndex, snapshot: snapshot) }
    }

    func storeSnapshot<Snapshot: Encodable>(_ playing: Playing, stepIndex: Int, snapshot: Snapshot) async {
        await progressRepo.saveSession(
            gameType: gameType,
            level: playing.level ?? 0,
            contentSeed: contentSeed,
            stepIndex: stepIndex,
            livePoints: playing.livePoints,
            snapshot: snapshot
        )
    }
}
