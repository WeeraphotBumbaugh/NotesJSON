//
//  CreateEditView.swift
//  NotesJSON
//
//  Created by Weeraphot Bumbaugh on 9/13/25.
//
import SwiftUI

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
                title = note.title ?? ""
                content = note.content ?? ""
            }
        }
    }

    private func save() {
        note.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        note.content = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if note.timestamp == nil { note.timestamp = Date() }
        try? ctx.save()
    }
    private func cancelIfNew() {
        // If user cancels a brand-new draft, discard it
        if note.objectID.isTemporaryID {
            ctx.delete(note)
            try? ctx.save()
        }
    }
}
