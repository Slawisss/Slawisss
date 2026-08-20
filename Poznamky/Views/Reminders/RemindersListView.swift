import SwiftUI
import SwiftData

struct RemindersListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Reminder.createdAt, order: .reverse) private var allReminders: [Reminder]
    @State private var searchText = ""
    @State private var showCompleted = false
    @State private var newReminder: Reminder?

    private var activeReminders: [Reminder] {
        allReminders.filter { !$0.isCompleted && matchesSearch($0) }
    }

    private var completedReminders: [Reminder] {
        allReminders.filter { $0.isCompleted && matchesSearch($0) }
    }

    private func matchesSearch(_ reminder: Reminder) -> Bool {
        searchText.isEmpty || reminder.title.localizedCaseInsensitiveContains(searchText)
    }

    private var overdue: [Reminder] { activeReminders.filter(\.isOverdue) }
    private var today: [Reminder] {
        activeReminders.filter { $0.dueDate?.isToday == true && !$0.isOverdue }
    }
    private var upcoming: [Reminder] {
        activeReminders.filter { r in
            guard let due = r.dueDate else { return false }
            return !r.isOverdue && !due.isToday && due > Date()
        }.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }
    private var noDate: [Reminder] {
        activeReminders.filter { $0.dueDate == nil }
            .sorted { $0.priority > $1.priority }
    }

    var body: some View {
        NavigationStack {
            List {
                reminderSection("Po termínu", reminders: overdue, tint: .red)
                reminderSection("Dnes", reminders: today, tint: .blue)
                reminderSection("Nadcházející", reminders: upcoming, tint: .primary)
                reminderSection("Bez data", reminders: noDate, tint: .secondary)

                if !completedReminders.isEmpty {
                    Section {
                        DisclosureGroup("Dokončeno (\(completedReminders.count))", isExpanded: $showCompleted) {
                            ForEach(completedReminders) { reminder in
                                ReminderRow(reminder: reminder)
                            }
                            .onDelete { deleteReminders(completedReminders, at: $0) }
                        }
                    }
                }

                if allReminders.isEmpty {
                    ContentUnavailableView("Žádné připomínky", systemImage: "checklist", description: Text("Klepni na + pro přidání připomínky."))
                }
            }
            .navigationTitle("Připomínky")
            .searchable(text: $searchText, prompt: "Hledat připomínky")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        let reminder = Reminder(title: "")
                        modelContext.insert(reminder)
                        newReminder = reminder
                    } label: {
                        Label("Nová připomínka", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $newReminder) { reminder in
                NavigationStack {
                    ReminderEditorView(reminder: reminder, isNew: true)
                }
            }
            .navigationDestination(for: Reminder.self) { reminder in
                ReminderEditorView(reminder: reminder)
            }
        }
    }

    @ViewBuilder
    private func reminderSection(_ title: String, reminders: [Reminder], tint: Color) -> some View {
        if !reminders.isEmpty {
            Section(title) {
                ForEach(reminders) { reminder in
                    ReminderRow(reminder: reminder)
                }
                .onDelete { deleteReminders(reminders, at: $0) }
            }
        }
    }

    private func deleteReminders(_ source: [Reminder], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(source[index])
        }
    }
}

struct ReminderRow: View {
    @Bindable var reminder: Reminder

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                withAnimation {
                    reminder.isCompleted.toggle()
                    reminder.completedAt = reminder.isCompleted ? Date() : nil
                }
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(reminder.isCompleted ? Color.accentColor : Color(hex: reminder.priority.colorHex))
            }
            .buttonStyle(.plain)

            NavigationLink(value: reminder) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(reminder.title)
                        .strikethrough(reminder.isCompleted)
                        .foregroundStyle(reminder.isCompleted ? .secondary : .primary)
                    HStack(spacing: 6) {
                        if let due = reminder.dueDate {
                            Text(due.formatted(.medium, timeStyle: reminder.hasTime ? .short : .none))
                                .font(.caption)
                                .foregroundStyle(reminder.isOverdue ? .red : .secondary)
                        }
                        PriorityBadge(priority: reminder.priority)
                    }
                }
            }
        }
    }
}
