//
//  GameLaunchView.swift
//  SwahiLib
//
//  Opens the right game screen for a navigation route.
//

import SwiftUI

struct GameLaunchView: View {
    let launch: GameLaunch

    var body: some View {
        switch launch.kind {
            case .quiz:
                QuizView(
                    challengeId: launch.challengeId, activityId: launch.activityId,
                    difficulty: launch.difficulty, questionCount: launch.questionCount, source: .words
                )
            case .proverbQuiz:
                QuizView(
                    challengeId: launch.challengeId, activityId: launch.activityId,
                    difficulty: launch.difficulty, questionCount: launch.questionCount, source: .proverbs
                )
            case .wordBuilder:
                WordBuilderView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
            case .sentenceBuilder:
                SentenceBuilderView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
            case .spelling:
                SpellingView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
            case .crossword:
                CrosswordView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
            case .wordSearch:
                SudokuView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
            case .hangman:
                HangmanView(challengeId: launch.challengeId, activityId: launch.activityId, difficulty: launch.difficulty)
        }
    }
}
