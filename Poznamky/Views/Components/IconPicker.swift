import SwiftUI

struct IconPicker: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss

    static let icons: [String] = [
        "📝", "📄", "📌", "📚", "💡", "🎯", "✅", "📅",
        "🏠", "💼", "🎓", "🛒", "❤️", "⭐️", "🔥", "🌱",
        "🍎", "✈️", "🎬", "🎵", "💻", "🧠", "🏋️", "🧾",
        "📈", "🗂️", "🎁", "🔧", "🌟", "☀️", "🌙", "📷"
    ]

    let columns = Array(repeating: GridItem(.flexible()), count: 6)

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Self.icons, id: \.self) { icon in
                        Button {
                            selection = icon
                            dismiss()
                        } label: {
                            Text(icon)
                                .font(.system(size: 28))
                                .frame(width: 44, height: 44)
                                .background(selection == icon ? Color.accentColor.opacity(0.2) : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Zvolit ikonu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zavřít") { dismiss() }
                }
            }
        }
    }
}
