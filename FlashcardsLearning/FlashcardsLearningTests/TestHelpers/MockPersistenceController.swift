//
//  MockPersistenceController.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-08.
//

import CoreData
import Foundation

/// In-memory CoreData stack for unit testing
/// Provides isolated test environment without affecting production data
class MockPersistenceController {
    static let shared = MockPersistenceController()
    
    let container: NSPersistentContainer
    
    /// Initialize with in-memory store
    init(inMemory: Bool = true) {
        container = NSPersistentContainer(name: "FlashcardsModel")
        
        if inMemory {
            // Use in-memory store for tests (data not persisted)
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Failed to load CoreData stack: \(error.localizedDescription)")
            }
        }
        
        // Ensure context is ready
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    /// Create a new background context for testing
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
    
    /// Save changes to context
    func save(context: NSManagedObjectContext = MockPersistenceController.shared.container.viewContext) throws {
        if context.hasChanges {
            try context.save()
        }
    }
    
    /// Clear all data from the test database
    func clearAllData() {
        let entities = container.managedObjectModel.entities
        entities.forEach { entity in
            if let entityName = entity.name {
                let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
                let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
                
                do {
                    try container.viewContext.execute(deleteRequest)
                    try container.viewContext.save()
                } catch {
                    print("Failed to clear entity \(entityName): \(error)")
                }
            }
        }
    }
    
    /// Convenience method to fetch all objects of a given type
    func fetchAll<T: NSManagedObject>(_ type: T.Type, in context: NSManagedObjectContext? = nil) -> [T] {
        let context = context ?? container.viewContext
        let fetchRequest = NSFetchRequest<T>(entityName: String(describing: type))
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Failed to fetch \(type): \(error)")
            return []
        }
    }
    
    /// Count objects of a given type
    func count<T: NSManagedObject>(_ type: T.Type, in context: NSManagedObjectContext? = nil) -> Int {
        let context = context ?? container.viewContext
        let fetchRequest = NSFetchRequest<T>(entityName: String(describing: type))
        
        do {
            return try context.count(for: fetchRequest)
        } catch {
            print("Failed to count \(type): \(error)")
            return 0
        }
    }
}
