import Foundation
import Testing
@testable import Breathe

/// Состояние приложения и сохранение данных. Хранилище — в памяти, без UserDefaults.
struct StoreTests {
    private func draft(name: String) -> BreathMode {
        BreathMode(name: name, goal: "", icon: "sparkles",
                   phases: [Phase(kind: .inhale, seconds: 4), Phase(kind: .exhale, seconds: 4)],
                   minutes: 3)
    }

    @Test func firstLaunchHasBuiltInModes() {
        let store = Store(storage: MemoryStorage())
        #expect(store.modes.map(\.name) == BreathMode.defaults.map(\.name))
        #expect(store.sessions.isEmpty)
    }

    @Test func invalidModeKeepsListAndStorageUnchanged() {
        let storage = MemoryStorage()
        let store = Store(storage: storage)
        let before = store.modes

        let error = store.saveMode(draft(name: "   "))

        #expect(error == .emptyName)
        #expect(store.modes == before)
        #expect(storage.values[Store.Keys.modes] == nil) // в хранилище ничего не записано
    }

    @Test func savedModeSurvivesRestart() {
        let storage = MemoryStorage()
        Store(storage: storage).saveMode(draft(name: "Утро"))

        let restarted = Store(storage: storage) // как будто приложение открыли заново
        #expect(restarted.modes.contains { $0.name == "Утро" })
    }

    @Test func editingModeReplacesIt() {
        let store = Store(storage: MemoryStorage())
        var mode = draft(name: "Утро")
        store.saveMode(mode)
        mode.name = "Вечер"
        store.saveMode(mode)

        #expect(store.modes.filter { $0.id == mode.id }.map(\.name) == ["Вечер"])
    }

    @Test func builtInModeIsNotDeleted() {
        let store = Store(storage: MemoryStorage())
        store.deleteMode(store.modes[0])
        #expect(store.modes.count == BreathMode.defaults.count)
    }

    @Test func customModeIsDeleted() {
        let store = Store(storage: MemoryStorage())
        let mode = draft(name: "Утро")
        store.saveMode(mode)
        store.deleteMode(mode)
        #expect(!store.modes.contains { $0.id == mode.id })
    }

    @Test func sessionIsRecordedAndSurvivesRestart() {
        let storage = MemoryStorage()
        let added = Store(storage: storage).recordSession(modeName: "Сон 4-7-8", seconds: 300)

        #expect(added)
        #expect(Store(storage: storage).sessions.first?.seconds == 300)
    }

    @Test func timerSessionAtRecordingThresholdSurvivesRestart() {
        let mode = BreathMode.defaults[0]
        for (ticks, expected) in [(99, [Int]()), (100, [10]), (101, [10]),
                                  (199, [19]), (200, [20]), (201, [20])] {
            let storage = MemoryStorage()
            var engine = BreathingEngine(mode: mode)
            engine.toggle()
            for _ in 0..<ticks { engine.tick(by: 0.1) }

            Store(storage: storage).recordSession(modeName: mode.name, seconds: Int(engine.elapsed))
            let restored = Store(storage: storage).sessions.map(\.seconds)
            #expect(restored == expected, "Шагов таймера: \(ticks)")
        }
    }

    @Test func tooShortSessionIsNotRecorded() {
        let store = Store(storage: MemoryStorage())
        let added = store.recordSession(modeName: "Успокоение", seconds: SessionRules.minimumSeconds - 1)

        #expect(!added)
        #expect(store.sessions.isEmpty)
    }

    @Test func corruptedDataFallsBackToDefaults() {
        let storage = MemoryStorage()
        storage.values[Store.Keys.modes] = Data("не json".utf8)

        let store = Store(storage: storage)
        #expect(store.modes.count == BreathMode.defaults.count)
    }
}
