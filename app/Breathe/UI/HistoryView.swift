import SwiftUI

/// История: итоги и список сессий.
struct HistoryView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                // Три карточки с итогами.
                Section {
                    HStack(spacing: 10) {
                        StatCard(title: "Сегодня", value: Stats.format(store.todaySeconds))
                        StatCard(title: "За неделю", value: Stats.format(store.weekSeconds))
                        StatCard(title: "Сессий", value: "\(store.sessions.count)")
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                Section("Последние сессии") {
                    if store.sessions.isEmpty {
                        Text("Пока пусто. Сессии от \(SessionRules.minimumSeconds) секунд появятся здесь.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(store.sessions) { session in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.modeName)
                                    .font(.headline)
                                Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(Stats.format(session.seconds))
                                .foregroundStyle(.teal)
                        }
                    }
                }
            }
            .navigationTitle("История")
        }
    }
}

/// Карточка с одной цифрой.
struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title3.bold())
            Text(title)
                .font(.caption)
                .opacity(0.8)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(calmGradient, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
