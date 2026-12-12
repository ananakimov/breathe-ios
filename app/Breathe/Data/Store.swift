import Foundation
import Observation

/// Состояние приложения: режимы и история.
/// Экраны читают отсюда данные и вызывают методы; менять массивы напрямую они не могут.
@Observable
final class Store {
    private(set) var modes: [BreathMode] = []
    private(set) var sessions: [Session] = []

    private let storage: any Storage

    enum Keys {
        static let modes = "modes"
        static let sessions = "sessions"
    }

    init(storage: any Storage = UserDefaultsStorage()) {
        self.storage = storage
        // Нет данных или они повреждены: начинаем со встроенных режимов и пустой истории.
        modes = Self.decode([BreathMode].self, from: storage.load(key: Keys.modes)) ?? BreathMode.defaults
        sessions = Self.decode([Session].self, from: storage.load(key: Keys.sessions)) ?? []
    }

    // MARK: Режимы

    /// Сохраняет режим, если он проходит правила. Возвращает ошибку или nil при успехе.
    /// При ошибке список и хранилище не меняются.
    @discardableResult
    func saveMode(_ draft: BreathMode) -> ModeError? {
        switch ModeRules.validate(draft) {
        case .failure(let error):
            return error
        case .success(let mode):
            if let index = modes.firstIndex(where: { $0.id == mode.id }) {
                modes[index] = mode
            } else {
                modes.append(mode)
            }
            persistModes()
            return nil
        }
    }

    /// Удаляет пользовательский режим. Встроенные не удаляются.
    func deleteMode(_ mode: BreathMode) {
        guard !mode.isBuiltIn else { return }
        modes.removeAll { $0.id == mode.id }
        persistModes()
    }

    // MARK: История

    /// Записывает сессию. Слишком короткие не записываются. Возвращает true, если запись добавлена.
    @discardableResult
    func recordSession(modeName: String, seconds: Int, date: Date = .now) -> Bool {
        guard SessionRules.shouldRecord(seconds: seconds) else { return false }
        sessions.insert(Session(modeName: modeName, date: date, seconds: seconds), at: 0) // новые сверху
        persistSessions()
        return true
    }

    var todaySeconds: Int { Stats.todaySeconds(sessions) }
    var weekSeconds: Int { Stats.weekSeconds(sessions) }

    // MARK: Сохранение в JSON

    private func persistModes() {
        if let data = try? JSONEncoder().encode(modes) {
            storage.save(data, key: Keys.modes)
        }
    }

    private func persistSessions() {
        if let data = try? JSONEncoder().encode(sessions) {
            storage.save(data, key: Keys.sessions)
        }
    }

    private static func decode<T: Decodable>(_ type: T.Type, from data: Data?) -> T? {
        guard let data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
