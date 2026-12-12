import SwiftUI

/// Редактор режима: название, фазы, длительность.
struct EditorView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State var mode: BreathMode            // копия, которую редактируем
    @State private var error: ModeError?   // подсказка после неудачного сохранения

    var body: some View {
        NavigationStack {
            Form {
                // Ошибка видна сверху формы, пока пользователь её не исправит.
                if let error {
                    Section {
                        Label(error.message, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }

                Section("Название") {
                    TextField("Например, Утро", text: $mode.name)
                    TextField("Цель (необязательно)", text: $mode.goal)
                }

                Section {
                    ForEach($mode.phases) { $phase in
                        HStack {
                            Picker("Фаза", selection: $phase.kind) {
                                ForEach(PhaseKind.allCases) { kind in
                                    Text(kind.title).tag(kind)
                                }
                            }
                            .labelsHidden()

                            Stepper("\(phase.seconds) сек", value: $phase.seconds, in: ModeRules.secondsRange)
                        }
                    }
                    .onDelete { mode.phases.remove(atOffsets: $0) }

                    Button("Добавить фазу", systemImage: "plus") {
                        mode.phases.append(Phase(kind: .hold, seconds: 4))
                    }
                } header: {
                    Text("Фазы")
                } footer: {
                    Text("Смахните фазу влево, чтобы удалить. Задержка — круг большой, пауза — маленький.")
                }

                Section("Длительность") {
                    Stepper("\(mode.minutes) мин", value: $mode.minutes, in: ModeRules.minutesRange)
                }
            }
            .navigationTitle("Режим")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: mode) { error = nil } // начали исправлять — подсказка исчезает
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: save)
                }
            }
        }
    }

    private func save() {
        if let problem = store.saveMode(mode) {
            error = problem   // список режимов не изменился
        } else {
            dismiss()
        }
    }
}
