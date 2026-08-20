import SwiftUI
import SwiftData

struct NoteEditorView: View {
    @Bindable var note: Note
    @State private var blocks: [NoteBlock] = []
    @State private var showIconPicker = false

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    Button {
                        showIconPicker = true
                    } label: {
                        Text(note.icon)
                            .font(.system(size: 34))
                    }
                    .buttonStyle(.plain)

                    TextField("Název stránky", text: $note.title)
                        .font(.title2.weight(.bold))
                }
                .padding(.vertical, 4)
            }

            Section {
                ForEach($blocks) { $block in
                    NoteBlockRow(block: $block)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                delete(block)
                            } label: {
                                Label("Smazat", systemImage: "trash")
                            }
                        }
                }
                .onMove { indices, newOffset in
                    blocks.move(fromOffsets: indices, toOffset: newOffset)
                }

                Menu {
                    Button { addBlock(.text) } label: { Label("Text", systemImage: "text.alignleft") }
                    Button { addBlock(.heading) } label: { Label("Nadpis", systemImage: "textformat.size") }
                    Button { addBlock(.bullet) } label: { Label("Odrážka", systemImage: "list.bullet") }
                    Button { addBlock(.checklist) } label: { Label("Úkol", systemImage: "checklist") }
                    Button { addBlock(.divider) } label: { Label("Oddělovač", systemImage: "minus") }
                } label: {
                    Label("Přidat blok", systemImage: "plus.circle.fill")
                }
            }
        }
        .navigationTitle(note.title.isEmpty ? "Bez názvu" : note.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    note.isPinned.toggle()
                } label: {
                    Image(systemName: note.isPinned ? "pin.fill" : "pin")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .sheet(isPresented: $showIconPicker) {
            IconPicker(selection: $note.icon)
        }
        .onAppear {
            if blocks.isEmpty {
                blocks = note.blocks.isEmpty ? [NoteBlock(type: .text)] : note.blocks
            }
        }
        .onChange(of: blocks) { _, newBlocks in
            note.blocks = newBlocks
        }
    }

    private func addBlock(_ type: NoteBlockType) {
        blocks.append(NoteBlock(type: type))
    }

    private func delete(_ block: NoteBlock) {
        blocks.removeAll { $0.id == block.id }
    }
}
