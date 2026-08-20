import SwiftUI
import SwiftData

struct DayAgendaView: View {
    let date: Date
    @Query private var allEvents: [CalendarEvent]
    @Query private var allReminders: [Reminder]
    @State private var newEvent: CalendarEvent?
    @Environment(\.modelContext) private var modelContext

    init(date: Date) {
        self.date = date
        _allEvents = Query(sort: \CalendarEvent.startDate)
        _allReminders = Query(sort: \Reminder.createdAt)
    }

    private var dayEvents: [CalendarEvent] {
        allEvents.filter { $0.startDate.isSameDay(as: date) || ($0.startDate < date.endOfDay && $0.endDate >= date.startOfDay) }
    }

    private var dayReminders: [Reminder] {
        allReminders.filter { $0.dueDate?.isSameDay(as: date) == true }
    }

    var body: some View {
        List {
            if dayEvents.isEmpty && dayReminders.isEmpty {
                ContentUnavailableView("Žádné položky", systemImage: "calendar", description: Text("Tento den nemáš nic naplánováno."))
            }

            if !dayEvents.isEmpty {
                Section("Události") {
                    ForEach(dayEvents) { event in
                        NavigationLink(value: event) {
                            HStack {
                                Circle().fill(Color(hex: event.colorHex)).frame(width: 10, height: 10)
                                VStack(alignment: .leading) {
                                    Text(event.title).font(.body.weight(.medium))
                                    Text(event.isAllDay ? "Celý den" : "\(event.startDate.formatted(.none, timeStyle: .short)) – \(event.endDate.formatted(.none, timeStyle: .short))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete { offsets in
                        for i in offsets { modelContext.delete(dayEvents[i]) }
                    }
                }
            }

            if !dayReminders.isEmpty {
                Section("Připomínky") {
                    ForEach(dayReminders) { reminder in
                        ReminderRow(reminder: reminder)
                    }
                }
            }
        }
        .navigationTitle(date.formatted(.full))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: CalendarEvent.self) { event in
            EventEditorView(event: event)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    let event = CalendarEvent(title: "", startDate: date, endDate: date.adding(days: 0))
                    modelContext.insert(event)
                    newEvent = event
                } label: {
                    Label("Nová událost", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(item: $newEvent) { event in
            NavigationStack {
                EventEditorView(event: event, isNew: true)
            }
        }
    }
}
