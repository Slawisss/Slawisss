import SwiftUI
import SwiftData

struct ReminderEditorView: View {
    @Bindable var reminder: Reminder
    @State private var hasDueDate: Bool
    @Environment(\.dismiss) private var dismiss
    var isNew: Bool = false
    @Environment(\.modelContext) private var modelContext

    init(reminder: Reminder, isNew: Bool = false) {
        self.reminder = reminder
        self.isNew = isNew
        _hasDueDate = State(initialValue: reminder.dueDate != nil)
    }

    var body: some View {
        Form {
            Section {
                TextField("Název", text: $reminder.title)
                TextField("Poznámka", text: $reminder.notes, axis: .vertical)
            }

            Section {
                Toggle("Datum splnění", isOn: $hasDueDate.animation())
                if hasDueDate {
                    DatePicker("Datum", selection: dueDateBinding, displayedComponents: .date)
                    Toggle("Čas", isOn: $reminder.hasTime.animation())
                    if reminder.hasTime {
                        DatePicker("Čas", selection: dueDateBinding, displayedComponents: .hourAndMinute)
                    }
                    Picker("Opakování", selection: $reminder.repeatRule) {
                        ForEach(RepeatRule.allCases, id: \.self) { rule in
                            Text(rule.rawValue).tag(rule)
                        }
                    }
                }
            }

            Section {
                PriorityPicker(priority: $reminder.priority)
            }

            if !isNew {
                Section {
                    Button(role: .destructive) {
                        modelContext.delete(reminder)
                        dismiss()
                    } label: {
                        Text("Smazat připomínku")
                    }
                }
            }
        }
        .navigationTitle(isNew ? "Nová připomínka" : "Upravit připomínku")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Hotovo") {
                    if !hasDueDate {
                        reminder.dueDate = nil
                    } else if reminder.dueDate == nil {
                        reminder.dueDate = Date()
                    }
                    if reminder.title.trimmingCharacters(in: .whitespaces).isEmpty {
                        reminder.title = "Bez názvu"
                    }
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
        .onDisappear(perform: requestNotificationAuthorization)
    }

    /// O povolení žádáme až po zavření editoru, a jen když má připomínka termín.
    private func requestNotificationAuthorization() {
        guard !reminder.isDeleted, reminder.modelContext != nil,
              reminder.dueDate != nil, !reminder.isCompleted else { return }
        Task { await ReminderNotificationScheduler.shared.requestAuthorizationIfNeeded() }
    }

    private var dueDateBinding: Binding<Date> {
        Binding(
            get: { reminder.dueDate ?? Date() },
            set: { reminder.dueDate = $0 }
        )
    }
}
