import Foundation

/// Где хранятся данные. Протокол позволяет подменить хранилище в тестах.
protocol Storage {
    func load(key: String) -> Data?
    func save(_ data: Data, key: String)
}

/// Хранилище приложения: UserDefaults в памяти телефона. Сеть не используется.
struct UserDefaultsStorage: Storage {
    var defaults: UserDefaults = .standard

    func load(key: String) -> Data? {
        defaults.data(forKey: key)
    }

    func save(_ data: Data, key: String) {
        defaults.set(data, forKey: key)
    }
}

/// Хранилище в оперативной памяти: для тестов и превью.
final class MemoryStorage: Storage {
    var values: [String: Data] = [:]

    func load(key: String) -> Data? {
        values[key]
    }

    func save(_ data: Data, key: String) {
        values[key] = data
    }
}
