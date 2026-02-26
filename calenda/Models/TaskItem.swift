import CoreData
import SwiftUI

@objc(CDTaskItem)
public class CDTaskItem: NSManagedObject, Identifiable {
    @NSManaged public var title: String
    @NSManaged public var avatarCount: Int32
    @NSManaged public var startTime: String
    @NSManaged public var endTime: String
    @NSManaged public var durationMinutes: Int32
    @NSManaged public var cardColorHex: Int64
}

extension CDTaskItem {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDTaskItem> {
        return NSFetchRequest<CDTaskItem>(entityName: "CDTaskItem")
    }

    func toDisplay() -> TaskDisplay {
        TaskDisplay(
            id: objectID.uriRepresentation().absoluteString,
            title: title,
            avatarCount: Int(avatarCount),
            startTime: startTime,
            endTime: endTime,
            durationMinutes: Int(durationMinutes),
            cardColor: Color(hex: UInt(cardColorHex)),
            cardColorHex: UInt(cardColorHex)
        )
    }
}
