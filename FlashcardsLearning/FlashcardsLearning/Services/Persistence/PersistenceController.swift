//
//  PersistenceController.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import CoreData
import Foundation

/// CoreData persistence controller managing the app's data stack
/// Provides shared singleton for app-wide access and preview context for SwiftUI previews
class PersistenceController {
    /// Shared singleton instance for production use
    static let shared = PersistenceController()
    
    /// Preview instance with sample data for SwiftUI previews
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext
        
        // Create sample data for previews
        // TODO: Add sample deck and cards after CoreData entities are generated
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Failed to save preview data: \(nsError), \(nsError.userInfo)")
        }
        
        return controller
    }()
    
    let container: NSPersistentContainer
    
    /// Initialize CoreData stack
    /// - Parameter inMemory: If true, use in-memory store (for testing/previews)
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: Constants.coreDataModelName)
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Configure store description
        container.persistentStoreDescriptions.first?.setOption(
            true as NSNumber,
            forKey: NSPersistentHistoryTrackingKey
        )
        container.persistentStoreDescriptions.first?.setOption(
            true as NSNumber,
            forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey
        )
        
        // Load persistent stores
        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                // TODO: Implement proper error handling
                // For now, fatal error during development
                fatalError("Unresolved CoreData error \(error), \(error.userInfo)")
            }
        }
        
        // Configure view context
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        // Performance optimization: use batch faulting
        container.viewContext.stalenessInterval = 0
    }
    
    /// Create a new background context for performing work off the main thread
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
    
    /// Save changes in the given context
    /// - Parameter context: Context to save (defaults to view context)
    /// - Throws: CoreData save errors
    func save(context: NSManagedObjectContext? = nil) throws {
        let contextToSave = context ?? container.viewContext
        
        guard contextToSave.hasChanges else {
            return // No changes to save
        }
        
        do {
            try contextToSave.save()
        } catch {
            // Rollback on error
            contextToSave.rollback()
            throw error
        }
    }
    
    /// Perform a background task with a private context
    /// - Parameter block: Block to execute on background thread
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        container.performBackgroundTask(block)
    }
    
    /// Batch delete objects matching fetch request
    /// - Parameters:
    ///   - fetchRequest: Fetch request defining objects to delete
    ///   - context: Context to perform delete in (defaults to view context)
    /// - Throws: CoreData errors
    func batchDelete<T: NSManagedObject>(
        _ fetchRequest: NSFetchRequest<T>,
        in context: NSManagedObjectContext? = nil
    ) throws {
        let contextToUse = context ?? container.viewContext
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest as! NSFetchRequest<NSFetchRequestResult>)
        deleteRequest.resultType = .resultTypeObjectIDs
        
        let result = try contextToUse.execute(deleteRequest) as? NSBatchDeleteResult
        
        // Merge changes to view context
        if let objectIDArray = result?.result as? [NSManagedObjectID] {
            let changes = [NSDeletedObjectsKey: objectIDArray]
            NSManagedObjectContext.mergeChanges(
                fromRemoteContextSave: changes,
                into: [contextToUse]
            )
        }
    }
    
    /// Get the app's persistent store URL
    var storeURL: URL? {
        return container.persistentStoreDescriptions.first?.url
    }
}
