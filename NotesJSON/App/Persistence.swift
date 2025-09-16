//
//  Persistence.swift
//  NotesJSON
//
//  Created by Weeraphot Bumbaugh on 9/13/25.
//
import CoreData

struct PersistenceController {
    // Reuse a container everywhere
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let modelName = "Model"
        
        // Loads the model named "Model"
        container = NSPersistentContainer(name: modelName)

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        // Asynchronously create/open the memory stores
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved Core Data error: \(error), \(error.userInfo)")
            }
        }
    
        // Ensures viewContext (main UI thread) auto-merges changes from other contexts like background imports
        container.viewContext.automaticallyMergesChangesFromParent = true
        // If 2 contexts change same object, prefer properties from the one doing the merge. Avoids "save failed due to conflict" errors
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
