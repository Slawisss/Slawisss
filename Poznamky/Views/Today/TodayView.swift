import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var reminders: [Reminder]
    @Query private var events: [CalendarEvent]
    @Query(filter: #Predicate<Note> { $0.isPinned }, sort: \Note.updatedAt, order: .reverse)
    private var pinnedNotes: [Note]

    @State private var newReminder: Reminder?

    private var todaysEvents: [CalendarEvent] {
        events.filter { $0.startDate.isToday }.sorted { $0.startDate < $1.startDate }
    }

    private var todaysReminders: [Reminder] {
        reminders.filter { !$0.isCompleted && ($0.dueDate?.isToday == true || $0.isOverdue) }
            .sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Date().weekdayShort.capitalized)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(Date().formatted(.long))
                            .font(.largeTitle.weight(.bold))
                    }
                    .listRowSeparator(.hidden)
                }

                if !todaysEvents.isEmpty {
                    Section("Dnešní události") {
                        ForEach(todaysEvents) { event in
                            NavigationLink(value: event) {
                                HStack {
                                    Circle().fill(Color(hex: event.colorHex)).frame(width: 10, height: 10)
                                    VStack(alignment: .leading) {
                                        Text(event.title)
                                        if !event.isAllDay {
                                            Text(event.startDate.formatted(.none, timeStyle: .short))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Section("Připomínky") {
                    if todaysReminders.isEmpty {
                        Text("Dnes nemáš žádné připomínky. 🎉")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(todaysReminders) { reminder in
                            ReminderRow(reminder: reminder)
                        }
                    }
                    Button {
                        let reminder = Reminder(title: "", dueDate: Date())
                        modelContext.insert(reminder)
                        newReminder = reminder
                    } label: {
                        Label("Přidat připomínku", systemImage: "plus.circle")
                    }
                }

                if !pinnedNotes.isEmpty {
                    Section("Připnuté poznámky") {
                        ForEach(pinnedNotes) { note in
                            NavigationLink(value: note) {
                                HStack(spacing: 12) {
                                    Text(note.icon)
                                    Text(note.title.isEmpty ? "Bez názvu" : note.title)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Dnes")
            .navigationDestination(for: CalendarEvent.self) { event in
                EventEditorView(event: event)
            }
            .navigationDestination(for: Note.self) { note in
                NoteEditorView(note: note)
            }
            .navigationDestination(for: Reminder.self) { reminder in
                ReminderEditorView(reminder: reminder)
            }
            .sheet(item: $newReminder) { reminder in
                NavigationStack {
                    ReminderEditorView(reminder: reminder, isNew: true)
                }
            }
        }
    }
}
