//
//  ProverbQuizGenerator.swift
//  SwahiLib
//
//  Builds true/false and multiple-choice quizzes about the meaning of proverbs.
//

import Foundation

struct ProverbQuizGenerator {
    func generate(proverbs: [Proverb], difficulty: Difficulty, questionCount: Int, seed: Int) -> QuizSet {
        var random = SeededRandom(seed: seed)
        let pool = proverbs
            .filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty && !$0.meaning.trimmingCharacters(in: .whitespaces).isEmpty }
            .sorted { $0.rid < $1.rid }
        let setId = "proverb_\(seed)"
        guard !pool.isEmpty else { return QuizSet(id: setId, difficulty: difficulty, questions: []) }

        let targets = Array(pool.shuffled(using: &random).prefix(min(questionCount, pool.count)))
        let questions = targets.enumerated().map { index, proverb -> QuizQuestion in
            let distractors = pool.filter { $0.rid != proverb.rid }
            if index % 2 == 0 || distractors.count < 3 {
                return trueFalse(proverb, distractors, index, &random)
            }
            return multipleChoice(proverb, distractors, index, &random)
        }
        return QuizSet(id: setId, difficulty: difficulty, questions: questions)
    }

    private func multipleChoice(_ proverb: Proverb, _ pool: [Proverb], _ index: Int, _ random: inout SeededRandom) -> QuizQuestion {
        let correctText = proverb.meaning
        var seenTexts = Set<String>([correctText])
        let distractorTexts = pool.shuffled(using: &random)
            .map { $0.meaning }
            .filter { seenTexts.insert($0).inserted }
            .prefix(3)

        let options = (Array(distractorTexts) + [correctText]).shuffled(using: &random)
            .enumerated().map { QuizOption(id: "opt_\($0.offset)", text: $0.element) }
        let correctId = options.first { $0.text == correctText }?.id ?? ""

        return QuizQuestion(
            id: "pv_mc_\(proverb.rid)_\(index)",
            format: .multipleChoice,
            prompt: localizedFormat("quiz.prompt.proverbMeaning", proverb.title),
            options: options,
            correctOptionIds: [correctId],
            explanation: localizedFormat("quiz.explanation.means", proverb.title, correctText),
            sourceWordRid: proverb.rid
        )
    }

    private func trueFalse(_ proverb: Proverb, _ pool: [Proverb], _ index: Int, _ random: inout SeededRandom) -> QuizQuestion {
        let showTrue = Bool.random(using: &random)
        let shownText = showTrue ? proverb.meaning : (pool.shuffled(using: &random).first?.meaning ?? proverb.meaning)

        return QuizQuestion(
            id: "pv_tf_\(proverb.rid)_\(index)",
            format: .trueFalse,
            prompt: localizedFormat("quiz.prompt.proverbTrueFalse", proverb.title, shownText),
            options: trueFalseOptions(),
            correctOptionIds: [showTrue ? "true" : "false"],
            explanation: localizedFormat("quiz.explanation.actuallyMeans", proverb.title, proverb.meaning),
            sourceWordRid: proverb.rid
        )
    }
}
