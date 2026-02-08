//
//  Statistics+CoreDataProperties.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 9/2/26.
//
//

public import Foundation
public import CoreData


public typealias StatisticsCoreDataPropertiesSet = NSSet

extension Statistics {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Statistics> {
        return NSFetchRequest<Statistics>(entityName: "Statistics")
    }

    @NSManaged public var currentStreak: Int32
    @NSManaged public var id: UUID?
    @NSManaged public var lastStudyDate: Date?
    @NSManaged public var longestStreak: Int32
    @NSManaged public var totalReviews: Int64
    @NSManaged public var totalStudyTimeSeconds: Int32
    @NSManaged public var totalCardsStudied: Int64

}

extension Statistics : Identifiable {

}
