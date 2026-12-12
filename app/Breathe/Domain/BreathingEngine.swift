import Foundation

/// Логика таймера дыхания без интерфейса.
/// Экран только вызывает toggle(), tick(by:) и reset() и рисует результат.
struct BreathingEngine {
    let mode: BreathMode

    private(set) var isRunning = false
    private(set) var phaseIndex = 0          // номер текущей фазы
    private(set) var phaseTime = 0.0         // сколько секунд идёт текущая фаза
    private(set) var elapsed = 0.0           // сколько секунд идёт вся сессия
    private(set) var cueCount = 0            // растёт при старте и смене фазы (сигнал для вибрации)

    /// Режим должен пройти ModeRules.validate: в нём есть хотя бы одна фаза.
    init(mode: BreathMode) {
        precondition(!mode.phases.isEmpty, "Режим без фаз")
        self.mode = mode
    }

    // MARK: Состояние для экрана

    var phase: Phase { mode.phases[phaseIndex] }
    var totalSeconds: Double { Double(mode.minutes * 60) }
    var hasStarted: Bool { elapsed > 0 || isRunning }
    var isFinished: Bool { elapsed >= totalSeconds }
    var remainingSeconds: Int { Int((totalSeconds - elapsed).rounded(.up)) }
    var secondsLeftInPhase: Int { Int((Double(phase.seconds) - phaseTime).rounded(.up)) }

    /// Размер круга: 0.5 — маленький, 1 — большой.
    var scale: Double {
        guard hasStarted else { return 0.5 }
        let p = min(phaseTime / Double(phase.seconds), 1)
        let smooth = p * p * (3 - 2 * p) // плавный старт и конец
        switch phase.kind {
        case .inhale: return 0.5 + 0.5 * smooth
        case .exhale: return 1 - 0.5 * smooth
        case .hold: return 1
        case .rest: return 0.5
        }
    }

    // MARK: Действия

    /// Старт или пауза. После окончания сессии начинает заново.
    mutating func toggle() {
        if isFinished { reset() }
        if !isRunning && elapsed == 0 { cueCount += 1 } // сигнал на первый вдох
        isRunning.toggle()
    }

    /// Прошло dt секунд. Возвращает true, если сменилась фаза.
    @discardableResult
    mutating func tick(by dt: Double) -> Bool {
        guard isRunning, dt > 0 else { return false }

        elapsed = min(elapsed + dt, totalSeconds)
        phaseTime += dt

        var changed = false
        // Фаза закончилась: переходим к следующей, после последней — снова к первой.
        // Маленький допуск защищает от ошибок округления 0.1 + 0.1 + ...
        while phaseTime >= Double(phase.seconds) - 0.000_1 {
            phaseTime = max(phaseTime - Double(phase.seconds), 0)
            phaseIndex = (phaseIndex + 1) % mode.phases.count
            changed = true
        }
        if changed { cueCount += 1 }

        if isFinished { isRunning = false }
        return changed
    }

    /// Вернуть всё в начало.
    mutating func reset() {
        isRunning = false
        phaseIndex = 0
        phaseTime = 0
        elapsed = 0
    }
}
