# 🧩 Mini-Challenge (20 min): CRUD UI Only — Notes View Refresh

**Focus:** Update the **View layer only** (what shows on screen). Minimal logic; use your existing Core Data stack & `Note` entity. Anything unfinished → **homework**.

---

## ✅ Goals (do these first)

1) **Read (R):** Show a list of notes (title, 1-line content, date).
2) **Create (C):** Add a toolbar **+** button → open a sheet → create a new note → save.
3) **Update (U):** Tap a row to open the same sheet **pre-filled** → edit → save.
4) **Delete (D):** Swipe to delete.

> Keep it simple and visible. If in doubt, prefer a working minimal UI over features.

------

## 🧱 Starter scaffold (View only)

```swift
import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var ctx

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)],
        animation: .default
    ) private var notes: FetchedResults<Note>

    @State private var draft: Note? = nil          // nil = new, non-nil = edit
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    ContentUnavailableView("No Notes Yet", systemImage: "note.text", description: Text("Tap + to create your first one."))
                } else {List {
                        ForEach(notes) { n in
                            Button {
                                draft = n
                                showingEditor = true
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(n.title).font(.headline).lineLimit(1)
                                    Text(n.content).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                                    if let ts = n.timestamp {
                                        Text(ts.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Notes")
            .toolbar {ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // New note draft
                        let n = Note(context: ctx)
                        n.title = ""
                        n.content = ""
                        n.timestamp = Date()
                        draft = n
                        showingEditor = true
                    } label: { Label("Add", systemImage: "plus") }
                }
            }
            .sheet(item: $draft) { note in
                NoteEditorSheet(note: note)
            }
        }
    }private func deleteItems(at offsets: IndexSet) {
        offsets.map { notes[$0] }.forEach(ctx.delete)
        try? ctx.save()
    }
}


// Simple sheet for Create/Edit (View-only; saves on Done)
struct NoteEditorSheet: View {
    @Environment(\.managedObjectContext) private var ctx
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var note: Note
    @State private var title = ""
    @State private var content = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") { TextField("e.g. Project ideas", text: $title) }
                Section("Content") { TextEditor(text: $content).frame(minHeight: 160) }
            }
            .navigationTitle(note.objectID.isTemporaryID ? "New Note" : "Edit Note")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { cancelIfNew(); dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {Button("Done") { save(); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                title = note.title
                content = note.content
            }
        }
    }

    private func save() {
        note.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        note.content = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if note.timestamp == nil { note.timestamp = Date() }
        try? ctx.save()
    }private func cancelIfNew() {
        // If user cancels a brand-new draft, discard it
        if note.objectID.isTemporaryID {
            ctx.delete(note)
            try? ctx.save()
        }
    }
}
