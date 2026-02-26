import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let ctx = controller.container.viewContext
        let task = CDTaskItem(context: ctx)
        task.title = "You Have\nA Meeting"
        task.avatarCount = 2
        task.startTime = "3:00 PM"
        task.endTime = "3:30 PM"
        task.durationMinutes = 30
        task.cardColorHex = Int64(0xD4C07A)

        let reminder = CDReminderItem(context: ctx)
        reminder.title = "Review project docs"
        reminder.time = "2:00 PM"
        reminder.isCompleted = false

        try? ctx.save()
        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "calenda")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Core Data store failed: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
