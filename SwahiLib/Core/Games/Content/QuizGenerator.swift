//
//  QuizGenerator.swift
//  SwahiLib
//
//  Builds vocabulary and proverb quizzes from the dictionary content.
//

import Foundation

struct QuizGenerator {
    func generate(words: [Word], difficulty: Difficulty, questionCount: Int, seed: Int) -> QuizSet {
        var random = SeededRandom(seed: seed)
        let pool = words
            .filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty && $0.definitionText != nil }
            .sorted { $0.rid < $1.rid }
        let setId = "quiz_\(seed)"
        guard !pool.isEmpty else { return QuizSet(id: setId, difficulty: difficulty, questions: []) }

        let formats = formats(for: difficulty)
        let includeMatch = formats.contains(.matchWords) && pool.count >= 4
        let targetCount = max(1, includeMatch ? questionCount - 1 : questionCount)
        let targets = Array(pool.shuffled(using: &random).prefix(min(targetCount, pool.count)))

        var questions: [QuizQuestion] = []
        for (index, word) in targets.enumerated() {
            let distractors = pool.filter { $0.rid != word.rid }
            if distractors.count < 3 {
                questions.append(fillInBlank(word, index))
                continue
            }
            switch formats[index % formats.count] {
                case .multipleChoice: questions.append(multipleChoice(word, distractors, index, &random))
                case .trueFalse: questions.append(trueFalse(word, distractors, index, &random))
                case .fillInBlank: questions.append(fillInBlank(word, index))
                case .matchWords: break
            }
        }

        if includeMatch {
            let matchWords = Array(pool.shuffled(using: &random).prefix(4))
            questions.insert(matchQuestion(matchWords, seed), at: min(2, questions.count))
        }
        return QuizSet(id: setId, difficulty: difficulty, questions: questions)
    }

    private func formats(for difficulty: Difficulty) -> [QuizFormat] {
        switch difficulty {
            case .beginner: return [.multipleChoice, .trueFalse]
            case .intermediate: return [.multipleChoice, .trueFalse, .fillInBlank, .matchWords]
            case .advanced: return [.fillInBlank, .multipleChoice, .matchWords, .trueFalse]
        }
    }

    private func multipleChoice(_ word: Word, _ pool: [Word], _ index: Int, _ random: inout SeededRandom) -> QuizQuestion {
        let correctText = word.definitionText ?? ""
        let askForMeaning = Bool.random(using: &random)
        var seenTexts = Set<String>([correctText])
        let distractorTexts = pool.shuffled(using: &random)
            .compactMap { $0.definitionText }
            .filter { seenTexts.insert($0).inserted }
            .prefix(3)

        let options = (Array(distractorTexts) + [correctText]).shuffled(using: &random)
            .enumerated().map { QuizOption(id: "opt_\($0.offset)", text: $0.element) }
        let correctId = options.first { $0.text == correctText }?.id ?? ""
        let prompt = askForMeaning
            ? localizedFormat("quiz.prompt.meaning", word.title)
            : localizedFormat("quiz.prompt.chooseWord", correctText)

        return QuizQuestion(
            id: "mc_\(word.rid)_\(index)",
            format: .multipleChoice,
            prompt: prompt,
            options: options,
            correctOptionIds: [correctId],
            explanation: localizedFormat("quiz.explanation.means", word.title, correctText),
            sourceWordRid: word.rid
        )
    }

    private func trueFalse(_ word: Word, _ pool: [Word], _ index: Int, _ random: inout SeededRandom) -> QuizQuestion {
        let showTrue = Bool.random(using: &random)
        let correctText = word.definitionText ?? ""
        let shownText = showTrue
            ? correctText
            : (pool.shuffled(using: &random).compactMap { $0.definitionText }.first ?? correctText)

        return QuizQuestion(
            id: "tf_\(word.rid)_\(index)",
            format: .trueFalse,
            prompt: localizedFormat("quiz.prompt.trueFalse", word.title, shownText),
            options: trueFalseOptions(),
            correctOptionIds: [showTrue ? "true" : "false"],
            explanation: localizedFormat("quiz.explanation.actuallyMeans", word.title, correctText),
            sourceWordRid: word.rid
        )
    }

    private func fillInBlank(_ word: Word, _ index: Int) -> QuizQuestion {
        QuizQuestion(
            id: "fib_\(word.rid)_\(index)",
            format: .fillInBlank,
            prompt: localizedFormat("quiz.prompt.fillIn", word.definitionText ?? ""),
            expectedText: word.title,
            explanation: localizedFormat("quiz.explanation.answer", word.title),
            sourceWordRid: word.rid
        )
    }

    private func matchQuestion(_ words: [Word], _ seed: Int) -> QuizQuestion {
        var random = SeededRandom(seed: seed &+ 1)
        let left = words.map { QuizOption(id: String($0.rid), text: $0.title) }
        let right = words.shuffled(using: &random).map { QuizOption(id: String($0.rid), text: $0.definitionText ?? "") }
        return QuizQuestion(
            id: "match_\(seed)",
            format: .matchWords,
            prompt: localized("quiz.prompt.match"),
            matchLeft: left,
            matchRight: right,
            explanation: words.map { "\($0.title) = \($0.definitionText ?? "")" }.joined(separator: "; ")
        )
    }
}

func trueFalseOptions() -> [QuizOption] {
    [QuizOption(id: "true", text: localized("quiz.true")), QuizOption(id: "false", text: localized("quiz.false"))]
}
