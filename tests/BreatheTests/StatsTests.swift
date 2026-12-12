import Foundation
import Testing
@testable import Breathe

/// Статистика за сегодня и за неделю.
struct StatsTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Moscow")!
        return calendar
    }

    /// 11.12.2026, 15:00 по Москве.
    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 15))!
    }

    private func session(daysAgo: Int, seconds: Int) -> Session {
        let date = calendar.date(byAdding: .day, value: -daysAgo, to: now)!
        return Session(modeName: "Тест", date: date, seconds: seconds)
    }

    @Test func todayCountsOnlyToday() {
        let sessions = [session(daysAgo: 0, seconds: 300), session(daysAgo: 1, seconds: 120)]
        #expect(Stats.todaySeconds(sessions, now: now, calendar: calendar) == 300)
    }

    @Test func weekCountsLastSevenDays() {
        let sessions = [
            session(daysAgo: 0, seconds: 60),
            session(daysAgo: 6, seconds: 60),
            session(daysAgo: 7, seconds: 60)   // восьмой день назад не считается
        ]
        #expect(Stats.weekSeconds(sessions, now: now, calendar: calendar) == 120)
    }

    @Test func formatShowsSecondsAndMinutes() {
        #expect(Stats.format(45) == "45 сек")
        #expect(Stats.format(300) == "5 мин")
    }
}
