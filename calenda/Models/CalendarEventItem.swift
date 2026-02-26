import CoreData
import SwiftUI

@objc(CDCalendarEventItem)
public class CDCalendarEventItem: NSManagedObject, Identifiable {
    @NSManaged public var title: String
    @NSManaged public var tagColorHex: Int64
    @NSManaged public var date: String
    @NSManaged public var timeSlot: String
}

extension CDCalendarEventItem {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDCalendarEventItem> {
        return NSFetchRequest<CDCalendarEventItem>(entityName: "CDCalendarEventItem")
    }

    var tagColor: Color {
        Color(hex: UInt(tagColorHex))
    }
}
