import Foundation

/// Правило записи сессии в историю.
enum SessionRules {
    /// Сессии короче этого порога (случайное нажатие) не записываются.
    static let minimumSeconds = 10

    static func shouldRecord(seconds: Int) -> Bool {
        seconds >= minimumSeconds
    }
}

/// Подсчёт статистики. Дата и календарь передаются параметрами, поэтому функции легко тестировать.
enum Stats {
    static func total(_ sessions: [Session]) -> Int {
        sessions.reduce(0) { $0 + $1.seconds }
    }

    /// Секунды за сегодня.
    static func todaySeconds(_ sessions: [Session], now: Date = .now, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: now)
        return total(sessions.filter { $0.date >= start && $0.date <= now })
    }

    /// Секунды за последние 7 дней, включая сегодня.
    static func weekSeconds(_ sessions: [Session], now: Date = .now, calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        return total(sessions.filter { $0.date >= start && $0.date <= now })
    }

    /// 45 -> "45 сек", 300 -> "5 мин"
    static func format(_ seconds: Int) -> String {
        seconds < 60 ? "\(seconds) сек" : "\(seconds / 60) мин"
    }
}
