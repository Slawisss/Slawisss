import SwiftUI
import SwiftData

struct NotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.updatedAt, order: .reverse) private var allNotes: [Note]
    @Query(sort: \Folder.name) private var folders: [Folder]

    @State private var searchText = ""
    @State private var selectedFolder: Folder?
    @State private var showNewFolderAlert = false
    @State private var newFolderName = ""
    @State private var path = NavigationPath()

    private var filteredNotes: [Note] {
        var notes = allNotes
        if let selectedFolder {
            notes = notes.filter { $0.folder?.id == selectedFolder.id }
        }
        if !searchText.isEmpty {
            notes = notes.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.previewText.localizedCaseInsensitiveContains(searchText)
            }
        }
        return notes
    }

    private var pinnedNotes: [Note] { filteredNotes.filter(\.isPinned) }
    private var otherNotes: [Note] { filteredNotes.filter { !$0.isPinned } }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                if !folders.isEmpty {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                folderChip(nil, label: "Vše", icon: "tray.full")
                                ForEach(folders) { folder in
                                    folderChip(folder, label: folder.name, icon: folder.icon)
                                }
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                }

                if !pinnedNotes.isEmpty {
                    Section("Připnuté") {
                        ForEach(pinnedNotes) { note in
                            NoteRow(note: note)
                        }
                        .onDelete { deleteNotes(pinnedNotes, at: $0) }
                    }
                }

                Section(pinnedNotes.isEmpty ? "Stránky" : "Ostatní") {
                    ForEach(otherNotes) { note in
                        NoteRow(note: note)
                    }
                    .onDelete { deleteNotes(otherNotes, at: $0) }

                    if otherNotes.isEmpty && pinnedNotes.isEmpty {
                        ContentUnavailableView("Žádné poznámky", systemImage: "note.text", description: Text("Klepni na + pro vytvoření nové stránky."))
                    }
                }
            }
            .navigationTitle("Poznámky")
            .navigationDestination(for: Note.self) { note in
                NoteEditorView(note: note)
            }
            .searchable(text: $searchText, prompt: "Hledat poznámky")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showNewFolderAlert = true
                    } label: {
                        Label("Nová složka", systemImage: "folder.badge.plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: addNote) {
                        Label("Nová poznámka", systemImage: "square.and.pencil")
                    }
                }
            }
            .alert("Nová složka", isPresented: $showNewFolderAlert) {
                TextField("Název složky", text: $newFolderName)
                Button("Zrušit", role: .cancel) { newFolderName = "" }
                Button("Vytvořit") {
                    if !newFolderName.trimmingCharacters(in: .whitespaces).isEmpty {
                        modelContext.insert(Folder(name: newFolderName))
                    }
                    newFolderName = ""
                }
            }
        }
    }

    private func folderChip(_ folder: Folder?, label: String, icon: String) -> some View {
        Button {
            selectedFolder = folder
        } label: {
            HStack(spacing: 6) {
                if folder != nil {
                    Text(icon)
                } else {
                    Image(systemName: icon)
                }
                Text(label)
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedFolder?.id == folder?.id ? Color.accentColor.opacity(0.2) : Color(.secondarySystemBackground))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.leading, folder == nil ? 16 : 0)
        .padding(.trailing, 6)
    }

    private func addNote() {
        let note = Note(folder: selectedFolder)
        modelContext.insert(note)
        path.append(note)
    }

    private func deleteNotes(_ source: [Note], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(source[index])
        }
    }
}

private struct NoteRow: View {
    let note: Note

    var body: some View {
        NavigationLink(value: note) {
            HStack(spacing: 12) {
                Text(note.icon).font(.title2)
                VStack(alignment: .leading, spacing: 3) {
                    Text(note.title.isEmpty ? "Bez názvu" : note.title)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    Text(note.previewText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Text(note.updatedAt.formatted(.short))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
