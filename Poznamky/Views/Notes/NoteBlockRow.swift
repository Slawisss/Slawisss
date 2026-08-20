import SwiftUI

struct NoteBlockRow: View {
    @Binding var block: NoteBlock

    var body: some View {
        switch block.type {
        case .divider:
            Divider().padding(.vertical, 6)
        case .checklist:
            HStack(alignment: .top, spacing: 10) {
                Button {
                    block.isChecked.toggle()
                } label: {
                    Image(systemName: block.isChecked ? "checkmark.square.fill" : "square")
                        .foregroundStyle(block.isChecked ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain)
                TextField("Úkol", text: $block.content, axis: .vertical)
                    .strikethrough(block.isChecked)
                    .foregroundStyle(block.isChecked ? .secondary : .primary)
            }
        case .bullet:
            HStack(alignment: .top, spacing: 10) {
                Text("•").font(.body.weight(.bold))
                TextField("Položka seznamu", text: $block.content, axis: .vertical)
            }
        case .heading:
            TextField("Nadpis", text: $block.content, axis: .vertical)
                .font(.title3.weight(.bold))
        case .text:
            TextField("Napiš text…", text: $block.content, axis: .vertical)
                .font(.body)
        }
    }
}
