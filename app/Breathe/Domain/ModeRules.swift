import Foundation

/// Почему режим нельзя сохранить.
enum ModeError: Error, Equatable {
    case emptyName
    case nameTooLong
    case noPhases
    case invalidDuration

    /// Текст подсказки для пользователя.
    var message: String {
        switch self {
        case .emptyName:
            "Введите название режима"
        case .nameTooLong:
            "Название не длиннее \(ModeRules.maxNameLength) символов"
        case .noPhases:
            "Добавьте хотя бы одну фазу"
        case .invalidDuration:
            "Фаза — от \(ModeRules.secondsRange.lowerBound) до \(ModeRules.secondsRange.upperBound) сек, сессия — от \(ModeRules.minutesRange.lowerBound) до \(ModeRules.minutesRange.upperBound) мин"
        }
    }
}

/// Ключевое правило приложения: какой режим можно сохранить.
/// Правило одно для всех экранов и проверяется тестами без интерфейса.
enum ModeRules {
    static let maxNameLength = 30
    static let secondsRange = 1...20
    static let minutesRange = 1...30

    /// Проверяет черновик. Успех: режим с очищенным названием. Ошибка: причина отказа.
    static func validate(_ draft: BreathMode) -> Result<BreathMode, ModeError> {
        var mode = draft
        mode.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        mode.goal = draft.goal.trimmingCharacters(in: .whitespacesAndNewlines)

        if mode.name.isEmpty {
            return .failure(.emptyName)
        }
        if mode.name.count > maxNameLength {
            return .failure(.nameTooLong)
        }
        if mode.phases.isEmpty {
            return .failure(.noPhases)
        }
        let badPhase = mode.phases.contains { !secondsRange.contains($0.seconds) }
        if badPhase || !minutesRange.contains(mode.minutes) {
            return .failure(.invalidDuration)
        }
        return .success(mode)
    }
}
