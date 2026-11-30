//
//  QuizViewModel+Session.swift
//  SwahiLib
//
//  Starting a quiz session, judging answers, saving progress and handing out rewards.
//

import Foundation

extension QuizViewModel {
    func beginSession(resume: Bool, practice: Bool) async {
        startedAt = Date()
        let progress = await progressRepo.progress(for: gameType)
        let saved = resume ? await progressRepo.loadSession(gameType) : nil
        contentSeed = saved?.contentSeed ?? SeededRandom.newSeed()

        let set: QuizSet
        switch source {
            case .words:
                set = QuizGenerator().generate(words: wordRepo.fetchLocalData(), difficulty: difficulty, questionCount: questionCount, seed: contentSeed)
            case .proverbs:
                set = ProverbQuizGenerator().generate(proverbs: proverbRepo.fetchLocalData(), difficulty: difficulty, questionCount: questionCount, seed: contentSeed)
        }
        guard !set.questions.isEmpty else {
            phase = .empty
            return
        }

        var index = 0
        var answers: [QuizAnswer] = []
        var livePoints = 0
        if let saved, let data = saved.snapshotJson.data(using: .utf8),
           let snapshot = try? JSONDecoder().decode(QuizSnapshot.self, from: data) {
            answers = Array(snapshot.answers.prefix(set.questions.count))
            index = min(max(saved.stepIndex, 0), set.questions.count - 1)
            livePoints = saved.livePoints
        }

        soundPlayer.startMusic()
        phase = .playing(QuizPlaying(
            quizSet: set,
            index: index,
            answers: answers,
            previousPoints: progress.totalPoints,
            livePoints: livePoints,
            secondsRemaining: Self.stepSeconds,
            secondsTotal: Self.stepSeconds,
            practice: practice
        ))
        stepTimer.start(totalSeconds: Self.stepSeconds)
    }

    func submit(_ judge: (QuizQuestion) -> QuizAnswer) {
        guard case .playing(var state) = phase, !state.answered, !state.paused else { return }
        soundPlayer.play(.submit)
        stepTimer.stop()
        let answer = judge(state.question)
        soundPlayer.play(answer.correct ? .correct : .wrong)
        state.answers.append(answer)
        if answer.correct { state.livePoints += Self.pointsPerCorrect }
        state.answered = true
        phase = .playing(state)
        if !state.practice { Task { await saveSnapshot(state) } }
    }

    func handleTick(_ seconds: Int) {
        guard case .playing(var state) = phase else { return }
        state.secondsRemaining = seconds
        phase = .playing(state)
        if (1...5).contains(seconds) && !state.paused { soundPlayer.play(.tick, volume: 0.5) }
    }

    func handleExpired() {
        guard case .playing(var state) = phase, !state.answered else { return }
        soundPlayer.play(.timeUp)
        state.answers.append(QuizAnswer(questionId: state.question.id, correct: false))
        phase = .playing(state)
        if !state.practice { Task { await saveSnapshot(state) } }
        advance(state)
    }

    func advance(_ state: QuizPlaying) {
        guard case .playing(var current) = phase else { return }
        let nextIndex = state.index + 1
        if nextIndex >= state.quizSet.questions.count {
            finish(current)
            return
        }
        current.index = nextIndex
        current.secondsRemaining = Self.stepSeconds
        current.answered = false
        phase = .playing(current)
        stepTimer.start(totalSeconds: Self.stepSeconds)
    }

    func saveSnapshot(_ state: QuizPlaying) async {
        await progressRepo.saveSession(
            gameType: gameType,
            level: 0,
            contentSeed: contentSeed,
            stepIndex: state.index,
            livePoints: state.livePoints,
            snapshot: QuizSnapshot(answers: state.answers)
        )
    }

    func finish(_ state: QuizPlaying) {
        leave()
        let seconds = max(Int(Date().timeIntervalSince(startedAt)), 1)
        let result = QuizScorer.tally(state.answers, difficulty: difficulty, secondsSpent: seconds)

        if state.practice {
            phase = .finished(QuizFinished(
                result: result, quizSet: state.quizSet, answers: state.answers,
                unlocked: [], pointsEarned: 0, practice: true
            ))
            return
        }

        Task {
            let isProverb = source == .proverbs
            let outcome = await rewardService.finish(
                GameFinishInput(
                    activityType: isProverb ? .proverbChallenge : .vocabularyQuiz,
                    eventType: eventType,
                    title: localized(isProverb ? "quiz.title.proverb" : "quiz.title.vocabulary"),
                    difficulty: difficulty,
                    tallyXp: result.xpEarned,
                    isPerfect: result.isPerfect,
                    score: result.correctAnswers,
                    maxScore: result.totalQuestions,
                    secondsSpent: seconds,
                    challengeId: challengeId,
                    activityId: activityId,
                    level: 0,
                    livePoints: state.livePoints
                ),
                gameType: gameType
            )
            soundPlayer.play(.levelComplete)

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(QuizFinished(
                result: finalResult, quizSet: state.quizSet, answers: state.answers,
                unlocked: outcome.unlockedAchievements, pointsEarned: state.livePoints, practice: false
            ))
        }
    }
}
