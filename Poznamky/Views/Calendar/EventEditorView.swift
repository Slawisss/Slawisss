import SwiftUI
import SwiftData

struct EventEditorView: View {
    @Bindable var event: CalendarEvent
    var isNew: Bool = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Form {
            Section {
                TextField("Název", text: $event.title)
                TextField("Místo", text: $event.location)
                TextField("Poznámka", text: $event.notes, axis: .vertical)
            }

            Section {
                Toggle("Celý den", isOn: $event.isAllDay)
                DatePicker("Začátek", selection: startBinding, displayedComponents: event.isAllDay ? .date : [.date, .hourAndMinute])
                DatePicker("Konec", selection: endBinding, displayedComponents: event.isAllDay ? .date : [.date, .hourAndMinute])
            }

            Section("Barva") {
                ColorSwatchPicker(colorHex: $event.colorHex)
            }

            if !isNew {
                Section {
                    Button(role: .destructive) {
                        modelContext.delete(event)
                        dismiss()
                    } label: {
                        Text("Smazat událost")
                    }
                }
            }
        }
        .navigationTitle(isNew ? "Nová událost" : "Upravit událost")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Hotovo") {
                    if event.title.trimmingCharacters(in: .whitespaces).isEmpty {
                        event.title = "Bez názvu"
                    }
                    if event.endDate < event.startDate {
                        event.endDate = event.startDate
                    }
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
    }

    private var startBinding: Binding<Date> {
        Binding(get: { event.startDate }, set: { event.startDate = $0 })
    }

    private var endBinding: Binding<Date> {
        Binding(get: { event.endDate }, set: { event.endDate = $0 })
    }
}
