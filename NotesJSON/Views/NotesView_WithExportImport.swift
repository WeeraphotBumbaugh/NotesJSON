//
//  NotesView_WithExportImport.swift
//  NotesJSON
//
//  Created by Weeraphot Bumbaugh on 9/13/25.
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import CoreData

struct NotesView_WithExportImport: UIViewControllerRepresentable {
    let url: URL
    let onFinish: (Result<URL, Error>) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let vc = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: NotesView_WithExportImport
        init(_ parent: NotesView_WithExportImport) { self.parent = parent }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.onFinish(.failure(CancellationError()))
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            parent.onFinish(.success(urls.first ?? parent.url))
        }
    }
}

struct ImportPicker: UIViewControllerRepresentable {
    let ctx: NSManagedObjectContext
    let replace: Bool
    let onComplete: (Result<Void, Error>) -> Void
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let vc = UIDocumentPickerViewController(forOpeningContentTypes: [.json], asCopy: true)
        vc.allowsMultipleSelection = false
        vc.delegate = context.coordinator
        return vc
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: ImportPicker
        init(_ parent: ImportPicker) { self.parent = parent }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.onComplete(.failure(CancellationError()))
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else {
                parent.onComplete(.failure(NSError(domain: "Import", code: -1, userInfo: [NSLocalizedDescriptionKey: "No file selected."])))
                return
            }
            
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
            
            parent.ctx.perform { [weak self] in
                guard let self = self else { return }
                do {
                    try importNotes(from: url, into: self.parent.ctx, replace: self.parent.replace)
                    self.parent.onComplete(.success(()))
                } catch {
                    self.parent.onComplete(.failure(error))
                }
            }
        }
    }
}
