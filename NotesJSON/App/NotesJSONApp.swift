//
//  NotesJSONApp.swift
//  NotesJSON
//
//  Created by Weeraphot Bumbaugh on 9/13/25.
//
import SwiftUI
@main
struct NotesJSONApp: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            NotesView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}
