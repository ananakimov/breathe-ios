import SwiftUI
import Combine

/// Экран дыхания: круг, таймер, кнопки. Вся логика времени — в BreathingEngine.
struct BreathingView: View {
    let mode: BreathMode

    @Environment(Store.self) private var store
    @AppStorage("vibration") private var vibration = true // выбор запоминается

    @State private var engine: BreathingEngine
    @State private var isSaved = false

    // Тикает 10 раз в секунду.
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    init(mode: BreathMode) {
        self.mode = mode
        _engine = State(initialValue: BreathingEngine(mode: mode))
    }

    var body: some View {
        VStack(spacing: 32) {
            // Сколько осталось до конца сессии.
            Text(timeString(engine.remainingSeconds))
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityLabel("Осталось \(timeString(engine.remainingSeconds))")

            // Дышащий круг.
            ZStack {
                Circle()
                    .fill(.teal.opacity(0.12))
                Circle()
                    .fill(calmGradient)
                    .scaleEffect(engine.scale)
                    .animation(.linear(duration: 0.1), value: engine.scale)
                centerText
            }
            .frame(width: 300, height: 300)

            phasesRow
            controls
        }
        .padding()
        .navigationTitle(mode.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                vibration.toggle()
            } label: {
                Image(systemName: vibration ? "iphone.radiowaves.left.and.right" : "iphone.slash")
            }
            .accessibilityLabel(vibration ? "Выключить вибрацию" : "Включить вибрацию")
        }
        .onReceive(timer) { _ in
            engine.tick(by: 0.1)
            if engine.isFinished { saveSession() }
        }
        // Вибрация при старте и каждой смене фазы: сильная на вдохе, лёгкая на остальных.
        .sensoryFeedback(trigger: engine.cueCount) { _, _ in
            guard vibration else { return nil }
            return engine.phase.kind == .inhale ? .impact(weight: .heavy) : .impact(weight: .light)
        }
        // Экран не гаснет, пока идёт дыхание.
        .onChange(of: engine.isRunning) {
            UIApplication.shared.isIdleTimerDisabled = engine.isRunning
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            saveSession()
        }
    }

    /// Текст в центре круга.
    private var centerText: some View {
        VStack(spacing: 4) {
            if engine.isFinished {
                Text("Готово")
                    .font(.title.bold())
            } else if !engine.hasStarted {
                Text("Начнём?")
                    .font(.title2.bold())
            } else {
                Text(engine.phase.kind.title)
                    .font(.title2.bold())
                Text("\(engine.secondsLeftInPhase)")
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .monospacedDigit()
            }
        }
        .foregroundStyle(.white)
    }

    /// Ряд фаз, текущая подсвечена.
    private var phasesRow: some View {
        HStack(spacing: 8) {
            ForEach(Array(mode.phases.enumerated()), id: \.offset) { index, item in
                VStack(spacing: 2) {
                    Text(item.kind.title).font(.caption2)
                    Text("\(item.seconds)").font(.headline)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(
                    index == engine.phaseIndex && engine.hasStarted
                        ? Color.teal.opacity(0.25)
                        : Color(.secondarySystemBackground),
                    in: .capsule
                )
            }
        }
    }

    /// Кнопки «сброс» и «старт/пауза».
    private var controls: some View {
        HStack(spacing: 40) {
            Button(action: reset) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .frame(width: 56, height: 56)
                    .background(Color(.secondarySystemBackground), in: .circle)
            }
            .accessibilityLabel("Сбросить")

            Button(action: toggle) {
                Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .frame(width: 80, height: 80)
                    .background(calmGradient, in: .circle)
            }
            .accessibilityLabel(engine.isRunning ? "Пауза" : "Старт")
        }
        .buttonStyle(.plain)
    }

    // MARK: Действия

    private func toggle() {
        if engine.isFinished { isSaved = false } // новая сессия после окончания
        engine.toggle()
    }

    private func reset() {
        saveSession()
        engine.reset()
        isSaved = false
    }

    /// Записать сессию в историю один раз. Короткие сессии Store не запишет.
    private func saveSession() {
        guard !isSaved, engine.elapsed > 0 else { return }
        store.recordSession(modeName: mode.name, seconds: Int(engine.elapsed))
        isSaved = true
    }

    /// 125 -> "2:05"
    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
