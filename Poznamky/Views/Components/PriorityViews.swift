import SwiftUI

struct PriorityBadge: View {
    let priority: Priority

    var body: some View {
        if priority != .none {
            Text(priority.label)
                .font(.caption2.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color(hex: priority.colorHex).opacity(0.15))
                .foregroundStyle(Color(hex: priority.colorHex))
                .clipShape(Capsule())
        }
    }
}

struct PriorityPicker: View {
    @Binding var priority: Priority

    var body: some View {
        Picker("Priorita", selection: $priority) {
            ForEach(Priority.allCases, id: \.self) { p in
                Text(p.label).tag(p)
            }
        }
    }
}

struct ColorSwatchPicker: View {
    @Binding var colorHex: String

    var body: some View {
        HStack(spacing: 12) {
            ForEach(Color.paletteOptions, id: \.self) { hex in
                Circle()
                    .fill(Color(hex: hex))
                    .frame(width: 28, height: 28)
                    .overlay {
                        if colorHex == hex {
                            Circle().stroke(Color.primary, lineWidth: 2)
                                .padding(-3)
                        }
                    }
                    .onTapGesture { colorHex = hex }
            }
        }
    }
}

struct SectionHeaderView: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }
}
