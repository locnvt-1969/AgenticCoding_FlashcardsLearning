//
//  ReviewSession+CoreDataProperties.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 9/2/26.
//
//

public import Foundation
public import CoreData


public typealias ReviewSessionCoreDataPropertiesSet = NSSet

extension ReviewSession {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReviewSession> {
        return NSFetchRequest<ReviewSession>(entityName: "ReviewSession")
    }

    @NSManaged public var againCount: Int32
    @NSManaged public var cardsReviewed: Int32
    @NSManaged public var deckId: UUID?
    @NSManaged public var easyCount: Int32
    @NSManaged public var endedAt: Date?
    @NSManaged public var goodCount: Int32
    @NSManaged public var hardCount: Int32
    @NSManaged public var id: UUID?
    @NSManaged public var startedAt: Date?
    @NSManaged public var records: NSSet?

}

// MARK: Generated accessors for records
extension ReviewSession {

    @objc(addRecordsObject:)
    @NSManaged public func addToRecords(_ value: ReviewRecord)

    @objc(removeRecordsObject:)
    @NSManaged public func removeFromRecords(_ value: ReviewRecord)

    @objc(addRecords:)
    @NSManaged public func addToRecords(_ values: NSSet)

    @objc(removeRecords:)
    @NSManaged public func removeFromRecords(_ values: NSSet)

}

extension ReviewSession : Identifiable {

}
