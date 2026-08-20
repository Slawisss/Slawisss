import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Dnes", systemImage: "sun.max.fill") }

            NotesListView()
                .tabItem { Label("Poznámky", systemImage: "note.text") }

            RemindersListView()
                .tabItem { Label("Připomínky", systemImage: "checklist") }

            CalendarView()
                .tabItem { Label("Kalendář", systemImage: "calendar") }
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(for: [Note.self, Folder.self, Reminder.self, CalendarEvent.self], inMemory: true)
}
