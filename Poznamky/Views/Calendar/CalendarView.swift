import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var events: [CalendarEvent]
    @Query private var reminders: [Reminder]

    @State private var displayedMonth: Date = Date().startOfMonth
    @State private var selectedDate: Date = Date()

    private let calendar = Calendar.current
    private let weekdaySymbols = ["Po", "Út", "St", "Čt", "Pá", "So", "Ne"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthHeader

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    ForEach(daysInGrid, id: \.self) { day in
                        if let day {
                            dayCell(day)
                        } else {
                            Color.clear.frame(height: 40)
                        }
                    }
                }
                .padding(.horizontal)

                Divider().padding(.top, 12)

                List {
                    let dayEvents = events.filter { $0.startDate.isSameDay(as: selectedDate) }
                    let dayReminders = reminders.filter { $0.dueDate?.isSameDay(as: selectedDate) == true }

                    if dayEvents.isEmpty && dayReminders.isEmpty {
                        ContentUnavailableView("Žádné položky", systemImage: "calendar.badge.clock")
                            .listRowSeparator(.hidden)
                    } else {
                        if !dayEvents.isEmpty {
                            Section("Události") {
                                ForEach(dayEvents) { event in
                                    NavigationLink(value: event) {
                                        HStack {
                                            Circle().fill(Color(hex: event.colorHex)).frame(width: 10, height: 10)
                                            Text(event.title)
                                        }
                                    }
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
                }
                .listStyle(.plain)
            }
            .navigationTitle("Kalendář")
            .navigationDestination(for: CalendarEvent.self) { event in
                EventEditorView(event: event)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Dnes") {
                        withAnimation {
                            displayedMonth = Date().startOfMonth
                            selectedDate = Date()
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        DayAgendaView(date: selectedDate)
                    } label: {
                        Label("Detail dne", systemImage: "plus.circle.fill")
                    }
                }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation { displayedMonth = displayedMonth.adding(months: -1) }
            } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(displayedMonth.monthYearTitle)
                .font(.headline)
            Spacer()
            Button {
                withAnimation { displayedMonth = displayedMonth.adding(months: 1) }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private func dayCell(_ day: Date) -> some View {
        let isSelected = day.isSameDay(as: selectedDate)
        let isToday = day.isToday
        let hasItems = events.contains { $0.startDate.isSameDay(as: day) } || reminders.contains { $0.dueDate?.isSameDay(as: day) == true }

        return Button {
            selectedDate = day
        } label: {
            VStack(spacing: 3) {
                Text("\(day.dayNumber)")
                    .font(.subheadline.weight(isToday ? .bold : .regular))
                    .frame(width: 32, height: 32)
                    .background(isSelected ? Color.accentColor : (isToday ? Color.accentColor.opacity(0.15) : Color.clear))
                    .foregroundStyle(isSelected ? .white : .primary)
                    .clipShape(Circle())

                Circle()
                    .fill(hasItems ? Color.accentColor : .clear)
                    .frame(width: 5, height: 5)
            }
        }
        .buttonStyle(.plain)
    }

    private var daysInGrid: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: displayedMonth)
        // Convert to Monday-first index (weekday: Sun=1...Sat=7)
        let leadingEmpty = (firstWeekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: leadingEmpty)
        for dayOffset in 0..<range.count {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: displayedMonth) {
                days.append(date)
            }
        }
        while days.count % 7 != 0 {
            days.append(nil)
        }
        return days
    }
}
