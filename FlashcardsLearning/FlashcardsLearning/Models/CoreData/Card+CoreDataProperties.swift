//
//  Card+CoreDataProperties.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 9/2/26.
//
//

public import Foundation
public import CoreData


public typealias CardCoreDataPropertiesSet = NSSet

extension Card {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Card> {
        return NSFetchRequest<Card>(entityName: "Card")
    }

    @NSManaged public var answer: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var easeFactor: Float
    @NSManaged public var id: UUID?
    @NSManaged public var intervalDays: Int32
    @NSManaged public var lastReviewedAt: Date?
    @NSManaged public var learningState: String?
    @NSManaged public var nextReviewDate: Date?
    @NSManaged public var question: String?
    @NSManaged public var repetitions: Int32
    @NSManaged public var deck: Deck?
    @NSManaged public var reviewRecords: NSSet?

}

// MARK: Generated accessors for reviewRecords
extension Card {

    @objc(addReviewRecordsObject:)
    @NSManaged public func addToReviewRecords(_ value: ReviewRecord)

    @objc(removeReviewRecordsObject:)
    @NSManaged public func removeFromReviewRecords(_ value: ReviewRecord)

    @objc(addReviewRecords:)
    @NSManaged public func addToReviewRecords(_ values: NSSet)

    @objc(removeReviewRecords:)
    @NSManaged public func removeFromReviewRecords(_ values: NSSet)

}

extension Card : Identifiable {

}
