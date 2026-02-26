import CoreData

@objc(CDReminderItem)
public class CDReminderItem: NSManagedObject, Identifiable {
    @NSManaged public var title: String
    @NSManaged public var time: String
    @NSManaged public var isCompleted: Bool
}

extension CDReminderItem {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDReminderItem> {
        return NSFetchRequest<CDReminderItem>(entityName: "CDReminderItem")
    }

    func toDisplay() -> ReminderDisplay {
        ReminderDisplay(
            id: objectID.uriRepresentation().absoluteString,
            title: title,
            time: time,
            isCompleted: isCompleted
        )
    }
}
