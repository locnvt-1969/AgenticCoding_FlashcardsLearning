//
//  MigrationManager.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import CoreData
import Foundation

/// Manages CoreData schema migrations with backup and validation
/// Ensures data safety during app updates (per constitution principle V)
class MigrationManager {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    // MARK: - Migration Detection
    
    /// Check if migration is needed
    /// - Returns: True if migration is required
    func isMigrationNeeded() -> Bool {
        guard let storeURL = persistenceController.storeURL,
              FileManager.default.fileExists(atPath: storeURL.path) else {
            return false // No store exists yet
        }
        
        do {
            let metadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(
                ofType: NSSQLiteStoreType,
                at: storeURL,
                options: nil
            )
            
            let model = persistenceController.container.managedObjectModel
            return !model.isConfiguration(withName: nil, compatibleWithStoreMetadata: metadata)
        } catch {
            print("Failed to check migration status: \(error)")
            return false
        }
    }
    
    // MARK: - Backup
    
    /// Create backup of current database before migration
    /// - Returns: URL of backup file, or nil if backup failed
    @discardableResult
    func createBackup() -> URL? {
        guard let storeURL = persistenceController.storeURL else {
            print("No store URL available for backup")
            return nil
        }
        
        let backupFileName = "\(Constants.backupFilePrefix)_\(Date().timeIntervalSince1970).sqlite"
        let backupURL = getBackupDirectory().appendingPathComponent(backupFileName)
        
        do {
            // Create backup directory if needed
            try FileManager.default.createDirectory(
                at: getBackupDirectory(),
                withIntermediateDirectories: true,
                attributes: nil
            )
            
            // Copy store file
            try FileManager.default.copyItem(at: storeURL, to: backupURL)
            
            // Copy WAL and SHM files if they exist
            let walURL = storeURL.appendingPathExtension("wal")
            let shmURL = storeURL.appendingPathExtension("shm")
            
            if FileManager.default.fileExists(atPath: walURL.path) {
                try? FileManager.default.copyItem(
                    at: walURL,
                    to: backupURL.appendingPathExtension("wal")
                )
            }
            
            if FileManager.default.fileExists(atPath: shmURL.path) {
                try? FileManager.default.copyItem(
                    at: shmURL,
                    to: backupURL.appendingPathExtension("shm")
                )
            }
            
            print("Backup created at: \(backupURL.path)")
            return backupURL
        } catch {
            print("Failed to create backup: \(error)")
            return nil
        }
    }
    
    /// Get backup directory URL
    private func getBackupDirectory() -> URL {
        let documentsURL = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        return documentsURL.appendingPathComponent("Backups", isDirectory: true)
    }
    
    // MARK: - Rollback
    
    /// Restore database from most recent backup
    /// - Returns: True if restore successful
    @discardableResult
    func restoreFromBackup() -> Bool {
        guard let storeURL = persistenceController.storeURL else {
            print("No store URL available for restore")
            return false
        }
        
        // Find most recent backup
        guard let backupURL = getMostRecentBackup() else {
            print("No backup found for restore")
            return false
        }
        
        do {
            // Remove current store
            try FileManager.default.removeItem(at: storeURL)
            
            // Remove WAL and SHM files
            let walURL = storeURL.appendingPathExtension("wal")
            let shmURL = storeURL.appendingPathExtension("shm")
            try? FileManager.default.removeItem(at: walURL)
            try? FileManager.default.removeItem(at: shmURL)
            
            // Restore backup
            try FileManager.default.copyItem(at: backupURL, to: storeURL)
            
            // Restore WAL and SHM if they exist
            let backupWalURL = backupURL.appendingPathExtension("wal")
            let backupShmURL = backupURL.appendingPathExtension("shm")
            
            if FileManager.default.fileExists(atPath: backupWalURL.path) {
                try? FileManager.default.copyItem(at: backupWalURL, to: walURL)
            }
            
            if FileManager.default.fileExists(atPath: backupShmURL.path) {
                try? FileManager.default.copyItem(at: backupShmURL, to: shmURL)
            }
            
            print("Database restored from backup: \(backupURL.path)")
            return true
        } catch {
            print("Failed to restore from backup: \(error)")
            return false
        }
    }
    
    /// Get URL of most recent backup file
    private func getMostRecentBackup() -> URL? {
        let backupDir = getBackupDirectory()
        
        guard let backups = try? FileManager.default.contentsOfDirectory(
            at: backupDir,
            includingPropertiesForKeys: [.creationDateKey],
            options: .skipsHiddenFiles
        ) else {
            return nil
        }
        
        // Sort by creation date (most recent first)
        let sortedBackups = backups.sorted { url1, url2 in
            guard let date1 = try? url1.resourceValues(forKeys: [.creationDateKey]).creationDate,
                  let date2 = try? url2.resourceValues(forKeys: [.creationDateKey]).creationDate else {
                return false
            }
            return date1 > date2
        }
        
        return sortedBackups.first
    }
    
    // MARK: - Cleanup
    
    /// Delete old backups, keeping only the most recent N backups
    /// - Parameter keepCount: Number of recent backups to keep (default: 5)
    func cleanupOldBackups(keepCount: Int = 5) {
        let backupDir = getBackupDirectory()
        
        guard let backups = try? FileManager.default.contentsOfDirectory(
            at: backupDir,
            includingPropertiesForKeys: [.creationDateKey],
            options: .skipsHiddenFiles
        ) else {
            return
        }
        
        // Sort by creation date (most recent first)
        let sortedBackups = backups.sorted { url1, url2 in
            guard let date1 = try? url1.resourceValues(forKeys: [.creationDateKey]).creationDate,
                  let date2 = try? url2.resourceValues(forKeys: [.creationDateKey]).creationDate else {
                return false
            }
            return date1 > date2
        }
        
        // Delete old backups
        for backup in sortedBackups.dropFirst(keepCount) {
            try? FileManager.default.removeItem(at: backup)
            
            // Also remove associated WAL and SHM files
            let walURL = backup.appendingPathExtension("wal")
            let shmURL = backup.appendingPathExtension("shm")
            try? FileManager.default.removeItem(at: walURL)
            try? FileManager.default.removeItem(at: shmURL)
        }
    }
    
    // MARK: - Migration Validation
    
    /// Validate migration was successful by checking store can be opened
    /// - Returns: True if validation successful
    func validateMigration() -> Bool {
        guard let storeURL = persistenceController.storeURL else {
            return false
        }
        
        do {
            // Try to open store with current model
            let coordinator = NSPersistentStoreCoordinator(
                managedObjectModel: persistenceController.container.managedObjectModel
            )
            
            let store = try coordinator.addPersistentStore(
                ofType: NSSQLiteStoreType,
                configurationName: nil,
                at: storeURL,
                options: nil
            )
            
            // Remove the test store
            try coordinator.remove(store)
            
            return true
        } catch {
            print("Migration validation failed: \(error)")
            return false
        }
    }
}
