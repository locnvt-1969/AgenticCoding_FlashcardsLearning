//
//  AppSettings+CoreDataProperties.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 9/2/26.
//
//

public import Foundation
public import CoreData


public typealias AppSettingsCoreDataPropertiesSet = NSSet

extension AppSettings {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<AppSettings> {
        return NSFetchRequest<AppSettings>(entityName: "AppSettings")
    }

    @NSManaged public var dailyNewCardLimit: Int32
    @NSManaged public var dailyReviewLimit: Int32
    @NSManaged public var id: UUID?
    @NSManaged public var notificationsEnabled: Bool
    @NSManaged public var preferredTheme: String?

}

extension AppSettings : Identifiable {

}
