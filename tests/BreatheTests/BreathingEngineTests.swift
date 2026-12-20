import Testing
@testable import Breathe

/// Таймер дыхания: смена фаз, пауза, конец сессии.
struct BreathingEngineTests {
    /// Режим «вдох 4 — выдох 6», 1 минута.
    private let calm = BreathMode(
        name: "Тест", goal: "", icon: "leaf",
        phases: [Phase(kind: .inhale, seconds: 4), Phase(kind: .exhale, seconds: 6)],
        minutes: 1
    )

    @Test func timeDoesNotGoBeforeStart() {
        var engine = BreathingEngine(mode: calm)
        engine.tick(by: 5)
        #expect(engine.elapsed == 0)
        #expect(engine.hasStarted == false)
    }

    @Test func startGivesFirstCue() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()
        #expect(engine.isRunning)
        #expect(engine.cueCount == 1)
        #expect(engine.phase.kind == .inhale)
    }

    @Test func phasesChangeInOrderAndRepeat() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()

        let changedAfterInhale = engine.tick(by: 4)
        #expect(changedAfterInhale)
        #expect(engine.phase.kind == .exhale)

        engine.tick(by: 6)
        #expect(engine.phase.kind == .inhale) // после последней фазы снова первая
        #expect(engine.cueCount == 3)         // старт + две смены фазы
    }

    @Test func smallTicksChangePhaseOnTime() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()
        for _ in 0..<40 { engine.tick(by: 0.1) } // ровно 4 секунды
        #expect(engine.phase.kind == .exhale)
    }

    @Test func everyTickMatchesClockThroughLongestSession() throws {
        var mode = calm
        mode.minutes = ModeRules.minutesRange.upperBound
        var engine = BreathingEngine(mode: mode)
        engine.toggle()
        let duration = mode.minutes * 60
        for tick in 1...(duration * 10) {
            engine.tick(by: 0.1)
            let seconds = tick / 10
            let cycle = seconds % 10
            let phaseLeft = cycle < 4 ? 4 - cycle : 10 - cycle
            try #require(Int(engine.elapsed) == seconds, "Шаг \(tick)")
            try #require(engine.remainingSeconds == duration - seconds, "Шаг \(tick)")
            try #require(engine.secondsLeftInPhase == phaseLeft, "Шаг \(tick)")
        }
        #expect(engine.isFinished)
        #expect(!engine.isRunning)
    }

    @Test func pauseStopsTime() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()
        engine.tick(by: 2)
        engine.toggle() // пауза
        engine.tick(by: 10)
        #expect(engine.elapsed == 2)
        #expect(engine.phase.kind == .inhale)
    }

    @Test func sessionFinishesAndStops() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()
        engine.tick(by: 100)
        #expect(engine.isFinished)
        #expect(engine.isRunning == false)
        #expect(engine.elapsed == 60)
        #expect(engine.remainingSeconds == 0)
    }

    @Test func circleGrowsOnInhaleAndShrinksOnExhale() {
        var engine = BreathingEngine(mode: calm)
        #expect(engine.scale == 0.5)
        engine.toggle()
        engine.tick(by: 2)              // середина вдоха
        #expect(engine.scale > 0.5 && engine.scale < 1)
        engine.tick(by: 2 + 3)          // середина выдоха
        #expect(engine.scale > 0.5 && engine.scale < 1)
    }

    @Test func resetReturnsToStart() {
        var engine = BreathingEngine(mode: calm)
        engine.toggle()
        engine.tick(by: 5)
        engine.reset()
        #expect(engine.elapsed == 0)
        #expect(engine.phaseIndex == 0)
        #expect(engine.isRunning == false)
    }
}
