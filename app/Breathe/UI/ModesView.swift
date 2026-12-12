import SwiftUI

/// Список режимов.
struct ModesView: View {
    @Environment(Store.self) private var store
    @State private var editingMode: BreathMode? // режим, открытый в редакторе

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(store.modes) { mode in
                        NavigationLink(value: mode) {
                            ModeCard(mode: mode)
                        }
                        .buttonStyle(.plain)
                        // Долгое нажатие: изменить или удалить.
                        .contextMenu {
                            Button("Изменить", systemImage: "pencil") {
                                editingMode = mode
                            }
                            if !mode.isBuiltIn {
                                Button("Удалить", systemImage: "trash", role: .destructive) {
                                    store.deleteMode(mode)
                                }
                            }
                        }
                    }

                    Text("Удерживайте карточку, чтобы изменить или удалить режим")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding()
            }
            .navigationTitle("Дыхание")
            .navigationDestination(for: BreathMode.self) { mode in
                BreathingView(mode: mode)
            }
            .toolbar {
                Button("Новый режим", systemImage: "plus") {
                    editingMode = BreathMode.newDraft()
                }
            }
            .sheet(item: $editingMode) { mode in
                EditorView(mode: mode)
            }
        }
    }
}

/// Карточка одного режима.
struct ModeCard: View {
    let mode: BreathMode

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: mode.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(calmGradient, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(mode.name)
                    .font(.headline)
                if !mode.goal.isEmpty {
                    Text(mode.goal)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text("\(mode.pattern) · \(mode.minutes) мин")
                    .font(.caption)
                    .foregroundStyle(.teal)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}
