//
//  TextGameScorers.swift
//  SwahiLib
//
//  Scoring for the quiz, word builder, sentence builder and hangman games.
//

import Foundation

enum QuizScorer {
    static func checkChoice(_ question: QuizQuestion, selectedOptionId: String) -> QuizAnswer {
        QuizAnswer(
            questionId: question.id,
            selectedOptionIds: [selectedOptionId],
            correct: question.correctOptionIds.contains(selectedOptionId)
        )
    }

    static func checkTyped(_ question: QuizQuestion, typed: String) -> QuizAnswer {
        let expected = normalize(question.expectedText ?? "")
        return QuizAnswer(
            questionId: question.id,
            typedText: typed,
            correct: normalize(typed) == expected && !typed.trimmingCharacters(in: .whitespaces).isEmpty
        )
    }

    // A match question is right only when every word is joined to its own meaning.
    static func checkMatches(_ question: QuizQuestion, connectedPairs: [String: String]) -> QuizAnswer {
        let allCorrect = !question.matchLeft.isEmpty && question.matchLeft.allSatisfy { connectedPairs[$0.id] == $0.id }
        return QuizAnswer(
            questionId: question.id,
            selectedOptionIds: Set(connectedPairs.values),
            correct: allCorrect
        )
    }

    static func tally(_ answers: [QuizAnswer], difficulty: Difficulty, secondsSpent: Int, activity: ActivityType = .vocabularyQuiz) -> QuizResult {
        let total = answers.count
        let correct = answers.filter { $0.correct }.count
        let xpPerQuestion = RewardRules.activityXp(activity, difficulty) / max(total, 1)
        return QuizResult(
            totalQuestions: total,
            correctAnswers: correct,
            accuracy: total == 0 ? 0 : Double(correct) / Double(total),
            isPerfect: total > 0 && correct == total,
            xpEarned: max(xpPerQuestion * correct, correct > 0 ? 1 : 0),
            secondsSpent: secondsSpent
        )
    }

    private static func normalize(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

enum WordScorer {
    private static let hintPenalty = 0.2
    private static let minimumXpShare = 0.2

    static func checkAnswer(_ word: ScrambledWord, typed: String, hintsUsed: Int, secondsSpent: Int) -> WordRoundResult {
        WordRoundResult(
            wordId: word.id,
            correct: typed.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare(word.answer) == .orderedSame,
            hintsUsed: hintsUsed,
            secondsSpent: secondsSpent
        )
    }

    static func tally(_ rounds: [WordRoundResult], difficulty: Difficulty, secondsSpent: Int) -> WordSessionResult {
        let total = rounds.count
        let xpPerRound = Double(RewardRules.activityXp(.wordBuilder, difficulty) / max(total, 1))
        let xpEarned = rounds.filter { $0.correct }.reduce(0) { sum, round in
            let share = max(1 - hintPenalty * Double(round.hintsUsed), minimumXpShare)
            return sum + max(Int(xpPerRound * share), 1)
        }
        return WordSessionResult(
            totalWords: total,
            correctWords: rounds.filter { $0.correct }.count,
            totalHintsUsed: rounds.reduce(0) { $0 + $1.hintsUsed },
            xpEarned: xpEarned,
            secondsSpent: secondsSpent,
            isPerfect: total > 0 && rounds.allSatisfy { $0.correct && $0.hintsUsed == 0 }
        )
    }
}

enum SentenceScorer {
    static func check(_ question: SentenceQuestion, submittedOrder: [String]) -> Bool {
        submittedOrder == question.correctOrder
    }

    static func tally(_ results: [Bool], difficulty: Difficulty, secondsSpent: Int) -> SentenceResult {
        let total = results.count
        let correct = results.filter { $0 }.count
        let xpPerQuestion = RewardRules.activityXp(.sentenceBuilder, difficulty) / max(total, 1)
        return SentenceResult(
            totalQuestions: total,
            correctAnswers: correct,
            accuracy: total == 0 ? 0 : Double(correct) / Double(total),
            isPerfect: total > 0 && correct == total,
            xpEarned: max(xpPerQuestion * correct, correct > 0 ? 1 : 0),
            secondsSpent: secondsSpent
        )
    }
}

enum HangmanScorer {
    // Applies a guessed letter; repeats and finished rounds change nothing.
    static func guess(_ round: HangmanRound, letter: Character) -> HangmanRound {
        guard !round.isOver, !round.guessedLetters.contains(letter) else { return round }
        var updated = round
        updated.guessedLetters.insert(letter)
        if !round.answer.contains(letter) { updated.wrongGuesses += 1 }
        return updated
    }

    static func tally(_ rounds: [HangmanRound], difficulty: Difficulty, secondsSpent: Int) -> HangmanSessionResult {
        let total = rounds.count
        let won = rounds.filter { $0.isWon }.count
        let xpPerWord = RewardRules.activityXp(.hangman, difficulty) / max(total, 1)
        return HangmanSessionResult(
            totalWords: total,
            wonWords: won,
            xpEarned: max(xpPerWord * won, won > 0 ? 1 : 0),
            secondsSpent: secondsSpent,
            isPerfect: total > 0 && won == total
        )
    }
}
