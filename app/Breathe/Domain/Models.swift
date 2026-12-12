import Foundation

// Модели данных. Только Foundation: без SwiftUI и UIKit, поэтому их легко тестировать.

/// Вид фазы дыхания.
enum PhaseKind: String, Codable, CaseIterable, Identifiable {
    case inhale   // вдох: круг растёт
    case hold     // задержка после вдоха: круг большой
    case exhale   // выдох: круг уменьшается
    case rest     // пауза после выдоха: круг маленький

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inhale: "Вдох"
        case .hold: "Задержка"
        case .exhale: "Выдох"
        case .rest: "Пауза"
        }
    }
}

/// Одна фаза: что делать и сколько секунд.
struct Phase: Codable, Identifiable, Hashable {
    var id = UUID()
    var kind: PhaseKind
    var seconds: Int
}

/// Режим дыхания: фазы повторяются по кругу, пока не выйдет время сессии.
struct BreathMode: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var goal: String
    var icon: String          // имя иконки SF Symbols
    var phases: [Phase]
    var minutes: Int          // длительность сессии
    var isBuiltIn = false     // встроенный режим нельзя удалить

    /// Схема вроде «4-7-8».
    var pattern: String {
        phases.map { "\($0.seconds)" }.joined(separator: "-")
    }
}

/// Одна сессия в истории.
struct Session: Codable, Identifiable, Hashable {
    var id = UUID()
    var modeName: String
    var date: Date
    var seconds: Int
}

extension BreathMode {
    /// Встроенные режимы: появляются при первом запуске.
    static let defaults: [BreathMode] = [
        BreathMode(
            name: "Успокоение",
            goal: "Снять стресс и тревогу",
            icon: "leaf",
            phases: [
                Phase(kind: .inhale, seconds: 4),
                Phase(kind: .exhale, seconds: 6)
            ],
            minutes: 5,
            isBuiltIn: true
        ),
        BreathMode(
            name: "Сон 4-7-8",
            goal: "Расслабиться перед сном",
            icon: "moon.stars",
            phases: [
                Phase(kind: .inhale, seconds: 4),
                Phase(kind: .hold, seconds: 7),
                Phase(kind: .exhale, seconds: 8)
            ],
            minutes: 5,
            isBuiltIn: true
        )
    ]

    /// Черновик для кнопки «+».
    static func newDraft() -> BreathMode {
        BreathMode(
            name: "",
            goal: "",
            icon: "sparkles",
            phases: [
                Phase(kind: .inhale, seconds: 4),
                Phase(kind: .exhale, seconds: 4)
            ],
            minutes: 3
        )
    }
}
