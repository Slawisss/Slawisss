import Foundation
import SwiftData

enum NoteBlockType: String, Codable, CaseIterable {
    case heading
    case text
    case bullet
    case checklist
    case divider
}

struct NoteBlock: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var type: NoteBlockType
    var content: String = ""
    var isChecked: Bool = false
}

@Model
final class Folder {
    var id: UUID
    var name: String
    var icon: String
    var colorHex: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Note.folder)
    var notes: [Note]? = []

    init(name: String, icon: String = "📁", colorHex: String = "#8E8E93") {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.createdAt = Date()
    }
}

@Model
final class Note {
    var id: UUID
    var title: String
    var icon: String
    var blocksData: Data
    var isPinned: Bool
    var createdAt: Date
    var updatedAt: Date
    var folder: Folder?

    init(title: String = "Nová stránka", icon: String = "📝", blocks: [NoteBlock] = [NoteBlock(type: .text, content: "")], isPinned: Bool = false, folder: Folder? = nil) {
        self.id = UUID()
        self.title = title
        self.icon = icon
        self.blocksData = (try? JSONEncoder().encode(blocks)) ?? Data()
        self.isPinned = isPinned
        self.createdAt = Date()
        self.updatedAt = Date()
        self.folder = folder
    }

    var blocks: [NoteBlock] {
        get { (try? JSONDecoder().decode([NoteBlock].self, from: blocksData)) ?? [] }
        set {
            blocksData = (try? JSONEncoder().encode(newValue)) ?? Data()
            updatedAt = Date()
        }
    }

    var previewText: String {
        blocks.first(where: { !$0.content.trimmingCharacters(in: .whitespaces).isEmpty })?.content ?? "Prázdná stránka"
    }
}
