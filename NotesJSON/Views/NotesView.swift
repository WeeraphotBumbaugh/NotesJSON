//
//  NotesView.swift
//  NotesJSON
//
//  Created by Weeraphot Bumbaugh on 9/13/25.
//
import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var ctx

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)],
        animation: .default
    )
    private var notes: FetchedResults<Note>

    @State private var replaceOnImport = false   // optional toggle; set true to wipe first
    
    private enum ActiveSheet: Identifiable {
        case editor(Note)
        case export(URL)
        case `import`

        var id: String {
            switch self {
            case .editor(let note):
                // safe even for temporary IDs
                return "editor-" + note.objectID.uriRepresentation().absoluteString
            case .export: return "export"
            case .import: return "import"
            }
        }
    }

    @State private var activeSheet: ActiveSheet? = nil

    var body: some View {
        NavigationStack {
            mainContent
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Menu("Options", systemImage: "ellipsis.circle") {
                        Button {
                            do {
                                let url = try makeTemporaryExportFile(from: ctx)
                                activeSheet = .export(url)
                            } catch {
                                print("Export failed:", error.localizedDescription)
                            }
                        } label: {
                            Label("Export Notes", systemImage: "square.and.arrow.up.fill")
                        }
                        .disabled(notes.isEmpty)

                        Button("Import Notes", systemImage: "square.and.arrow.down.fill") {
                            replaceOnImport = false   // flip to true for full replace
                            activeSheet = .import
                        }

                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    addButton
                }
            }
            .sheet(item: $activeSheet, onDismiss: {
            }) { sheet in
                switch sheet {
                case .editor(let note):
                    NoteEditorSheet(note: note)
                        .onDisappear {
                            if note.isInserted,
                               (note.title?.isEmpty ?? true),
                               (note.content?.isEmpty ?? true) {
                                ctx.delete(note)
                                try? ctx.save()
                            }
                        }

                case .export(let url):
                    NotesView_WithExportImport(url: url) { result in
                        switch result {
                        case .success(let dest):
                            print("✅ Exported to:", dest.path)
                        case .failure(let err):
                            print("Export cancelled/failed:", err.localizedDescription)
                        }
                        // Remove temp file
                        try? FileManager.default.removeItem(at: url)
                        activeSheet = nil
                    }

                case .import:
                    ImportPicker(ctx: ctx, replace: replaceOnImport) { result in
                        switch result {
                        case .success:
                            print("✅ Import complete")
                        case .failure(let err):
                            print("Import cancelled/failed:", err.localizedDescription)
                        }
                        activeSheet = nil
                    }
                }
            }

        }
    }

    @ViewBuilder
    private var mainContent: some View {
        if notes.isEmpty {
            ContentUnavailableView(
                "No Notes Yet",
                systemImage: "note.text",
                description: Text("Tap + to create your first one.")
            )
        } else {
            notesList
        }
    }

    private var notesList: some View {
        List {
            ForEach(notes) { note in
                Button {
                    activeSheet = .editor(note)
                } label: {
                    NoteRow(note: note)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: deleteItems)
        }
        .listStyle(.insetGrouped)
    }
    
    private func deleteItems(at offsets: IndexSet) {
        offsets.map { notes[$0] }.forEach(ctx.delete)
        try? ctx.save()
    }

    private var addButton: some View {
        Button {
            let note = Note(context: ctx)
            note.title = ""
            note.content = ""
            note.timestamp = Date()
            activeSheet = .editor(note)
        } label: {
            Label("Add", systemImage: "plus")
        }

    }
}


private struct NoteRow: View {
    @ObservedObject var note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title ?? "")
                .font(.headline)
                .lineLimit(1)

            Text(note.content ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if let ts = note.timestamp {
                Text(ts.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
    }
}
