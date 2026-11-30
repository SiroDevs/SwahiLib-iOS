//
//  GameRewardService.swift
//  SwahiLib
//
//  Turns a finished game into XP, challenge progress, statistics and level unlocks.
//

import Foundation

struct GameFinishInput {
    let activityType: ActivityType
    let eventType: GameEventType
    let title: String
    let difficulty: Difficulty
    let tallyXp: Int
    let isPerfect: Bool
    let score: Int
    let maxScore: Int
    let secondsSpent: Int
    let challengeId: String?
    let activityId: String?
    var level: Int? = nil
    var livePoints: Int = 0
}

struct GameFinishOutcome {
    let xpEarned: Int
    let activityAward: AwardResult?
    let unlockedAchievements: [Achievement]
    let leveledUp: Bool
}

final class GameRewardService {
    private let engagementRepo: EngagementRepo
    private let progressRepo: GameProgressRepo

    init(engagementRepo: EngagementRepo, progressRepo: GameProgressRepo) {
        self.engagementRepo = engagementRepo
        self.progressRepo = progressRepo
    }

    // Gives out rewards for a real (non-practice) game and banks the level points.
    func finish(_ input: GameFinishInput, gameType: String) async -> GameFinishOutcome {
        var xpEarned = input.tallyXp
        var activityAward: AwardResult?

        if let challengeId = input.challengeId, let activityId = input.activityId {
            let completion = await engagementRepo.markActivityComplete(
                challengeId: challengeId,
                activityId: activityId,
                secondsSpent: input.secondsSpent
            )
            activityAward = completion?.activityAward
            xpEarned = RewardRules.activityXp(input.activityType, input.difficulty)
        } else if input.tallyXp > 0 {
            activityAward = await engagementRepo.awardXp(XpAward(
                source: input.isPerfect ? .perfectQuiz : .activityComplete,
                amount: input.tallyXp,
                activityType: input.activityType,
                secondsSpent: input.secondsSpent
            ))
        }

        let unlocked = await engagementRepo.recordLearningEvent(
            type: input.eventType,
            title: input.title,
            score: input.score,
            maxScore: input.maxScore,
            xpEarned: xpEarned,
            secondsSpent: input.secondsSpent
        )

        var leveledUp = false
        if let level = input.level {
            let before = await progressRepo.progress(for: gameType)
            leveledUp = level >= before.highestUnlockedLevel
            await progressRepo.completeLevel(gameType, level: level, pointsEarned: input.livePoints)
        } else {
            await progressRepo.clearSession(gameType)
        }

        return GameFinishOutcome(
            xpEarned: xpEarned,
            activityAward: activityAward,
            unlockedAchievements: unlocked,
            leveledUp: leveledUp
        )
    }
}
