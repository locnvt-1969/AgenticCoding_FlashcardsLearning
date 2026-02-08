//
//  ReviewRecord+CoreDataProperties.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 9/2/26.
//
//

public import Foundation
public import CoreData


public typealias ReviewRecordCoreDataPropertiesSet = NSSet

extension ReviewRecord {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReviewRecord> {
        return NSFetchRequest<ReviewRecord>(entityName: "ReviewRecord")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var newInterval: Int32
    @NSManaged public var previousInterval: Int32
    @NSManaged public var rating: String?
    @NSManaged public var reviewedAt: Date?
    @NSManaged public var timeSpentSeconds: Int32
    @NSManaged public var card: Card?
    @NSManaged public var session: ReviewSession?

}

extension ReviewRecord : Identifiable {

}
