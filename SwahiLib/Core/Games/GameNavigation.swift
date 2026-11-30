//
//  GameNavigation.swift
//  SwahiLib
//
//  The routes of the Chemsha Bongo tab and how challenge activities map to games.
//

import Foundation

enum GameKind: String, Hashable {
    case quiz
    case proverbQuiz
    case wordBuilder
    case sentenceBuilder
    case spelling
    case crossword
    case wordSearch
    case hangman

    var titleKey: String {
        switch self {
            case .quiz: return "game.quiz.title"
            case .proverbQuiz: return "quiz.title.proverb"
            case .wordBuilder: return "game.wordBuilder.title"
            case .sentenceBuilder: return "game.sentenceBuilder.title"
            case .spelling: return "game.spelling.title"
            case .crossword: return "game.crossword.title"
            case .wordSearch: return "game.sudoku.title"
            case .hangman: return "game.hangman.title"
        }
    }

    var symbol: String {
        switch self {
            case .quiz, .proverbQuiz: return "questionmark.bubble.fill"
            case .wordBuilder: return "textformat.abc"
            case .sentenceBuilder: return "text.alignleft"
            case .spelling: return "pencil.and.outline"
            case .crossword: return "square.grid.3x3.fill"
            case .wordSearch: return "magnifyingglass"
            case .hangman: return "figure.stand"
        }
    }
}

struct GameLaunch: Hashable {
    let kind: GameKind
    var challengeId: String? = nil
    var activityId: String? = nil
    var difficulty: Difficulty = .beginner
    var questionCount = 10
}

enum ProgressRoute: Hashable {
    case progress
    case challenges
    case achievements
    case statistics
}

enum GameNavigation {
    private static let challengeQuizQuestionCount = 5

    // The game to open for a challenge activity, or nil when it is completed without playing.
    static func launch(for challenge: Challenge, activity: ChallengeActivity) -> GameLaunch? {
        let kind: GameKind
        switch activity.type {
            case .vocabularyQuiz: kind = .quiz
            case .proverbChallenge: kind = .proverbQuiz
            case .wordBuilder: kind = .wordBuilder
            case .sentenceBuilder: kind = .sentenceBuilder
            case .spellingChallenge: kind = .spelling
            case .crossword: kind = .crossword
            case .sudoku: kind = .wordSearch
            case .hangman: kind = .hangman
            case .dailyRead, .streakVisit, .custom: return nil
        }
        return GameLaunch(
            kind: kind,
            challengeId: challenge.id,
            activityId: activity.id,
            difficulty: challenge.difficulty,
            questionCount: challengeQuizQuestionCount
        )
    }

    // The free-play game that matches a recommendation's event type.
    static func freePlay(forEventType type: String) -> GameLaunch {
        switch type {
            case "WORD_BUILDER": return GameLaunch(kind: .wordBuilder)
            case "SENTENCE_BUILDER": return GameLaunch(kind: .sentenceBuilder)
            case "SPELLING": return GameLaunch(kind: .spelling)
            case "CROSSWORD": return GameLaunch(kind: .crossword)
            case "SUDOKU": return GameLaunch(kind: .wordSearch)
            case "PROVERB": return GameLaunch(kind: .proverbQuiz)
            case "HANGMAN": return GameLaunch(kind: .hangman)
            default: return GameLaunch(kind: .quiz)
        }
    }
}
