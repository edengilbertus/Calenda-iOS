import SwiftUI
import CoreData
import Combine

final class CalendaViewModel: ObservableObject {
    private let context: NSManagedObjectContext

    @Published var selectedTab: Int = 0
    @Published var selectedSubTab: Int = 0

    @Published var tasks: [TaskDisplay] = []
    @Published var reminders: [ReminderDisplay] = []
    @Published var calendarDays: [CalendarDay] = []

    @Published var currentMonth: Date = Date()
    @Published var weekOffset: Int = 0
    @Published var totalWeeks: Int = 1

    @Published var dateInfo: DateInfo

    // Dialog states
    @Published var showAddTaskSheet = false
    @Published var editingTask: TaskDisplay?
    @Published var showAddEventSheet = false
    @Published var addEventDayIndex: Int = 0
    @Published var addEventSlotIndex: Int = 0
    @Published var editEventData: EditEventWrapper?
    @Published var showAddReminderSheet = false

    private var currentWeekDates: [Date] = []
    private var cachedEventEntities: [CDCalendarEventItem] = []
    private var clockTimer: Timer?

    private static let dayColors = AppColors.dayColors

    init(context: NSManagedObjectContext) {
        self.context = context
        self.dateInfo = Self.buildDateInfo()

        let today = Date()
        self.weekOffset = Self.getWeekOffsetForDate(today)

        loadTasks()
        loadReminders()
        generateCalendarDays(for: currentMonth)
        startClockUpdates()
    }

    deinit { clockTimer?.invalidate() }

    // MARK: - Clock

    private func startClockUpdates() {
        clockTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.dateInfo = Self.buildDateInfo() }
        }
    }

    // MARK: - Data Loading

    func loadTasks() {
        let request = CDTaskItem.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDTaskItem.title, ascending: true)]
        tasks = (try? context.fetch(request))?.map { $0.toDisplay() } ?? []
    }

    func loadReminders() {
        let request = CDReminderItem.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDReminderItem.title, ascending: true)]
        reminders = (try? context.fetch(request))?.map { $0.toDisplay() } ?? []
    }

    // MARK: - Tab

    func selectTab(_ tab: Int) { selectedTab = tab }
    func selectSubTab(_ subTab: Int) { selectedSubTab = subTab }

    // MARK: - Task Management

    func showAddTask() { showAddTaskSheet = true }

    func addTask(title: String, startTime: String, endTime: String, durationMinutes: Int, cardColorHex: UInt) {
        let item = CDTaskItem(context: context)
        item.title = title
        item.avatarCount = 1
        item.startTime = startTime
        item.endTime = endTime
        item.durationMinutes = Int32(durationMinutes)
        item.cardColorHex = Int64(cardColorHex)
        save()
        loadTasks()
        showAddTaskSheet = false
    }

    func deleteTask(_ display: TaskDisplay) {
        guard let obj = managedObject(for: display.id, type: CDTaskItem.self) else { return }
        context.delete(obj)
        save()
        loadTasks()
    }

    func showEditTask(_ task: TaskDisplay) { editingTask = task }

    func editTask(id: String, title: String, startTime: String, endTime: String, durationMinutes: Int, cardColorHex: UInt) {
        guard let obj = managedObject(for: id, type: CDTaskItem.self) else { return }
        obj.title = title
        obj.startTime = startTime
        obj.endTime = endTime
        obj.durationMinutes = Int32(durationMinutes)
        obj.cardColorHex = Int64(cardColorHex)
        save()
        loadTasks()
        editingTask = nil
    }

    // MARK: - Reminder Management

    func showAddReminder() { showAddReminderSheet = true }

    func addReminder(title: String, time: String) {
        let item = CDReminderItem(context: context)
        item.title = title
        item.time = time
        item.isCompleted = false
        save()
        loadReminders()
        showAddReminderSheet = false
    }

    func toggleReminder(_ display: ReminderDisplay) {
        guard let obj = managedObject(for: display.id, type: CDReminderItem.self) else { return }
        obj.isCompleted.toggle()
        save()
        loadReminders()
    }

    func deleteReminder(_ display: ReminderDisplay) {
        guard let obj = managedObject(for: display.id, type: CDReminderItem.self) else { return }
        context.delete(obj)
        save()
        loadReminders()
    }

    // MARK: - Calendar Navigation

    func navigateMonth(forward: Bool) {
        guard let newMonth = Calendar.current.date(byAdding: .month, value: forward ? 1 : -1, to: currentMonth) else { return }
        currentMonth = newMonth
        weekOffset = 0
        generateCalendarDays(for: newMonth)
    }

    func navigateWeek(forward: Bool) {
        let newOffset = forward ? min(weekOffset + 1, totalWeeks - 1) : max(weekOffset - 1, 0)
        guard newOffset != weekOffset else { return }
        weekOffset = newOffset
        generateCalendarDays(for: currentMonth)
    }

    func getMonthLabel(offset: Int) -> String {
        guard let month = Calendar.current.date(byAdding: .month, value: offset, to: currentMonth) else { return "" }
        let f = DateFormatter(); f.dateFormat = "MMM"
        return f.string(from: month).uppercased()
    }

    func getWeekLabel() -> String { "Week \(weekOffset + 1) of \(totalWeeks)" }

    // MARK: - Calendar Event Management

    func showAddEvent(dayIndex: Int, slotIndex: Int) {
        addEventDayIndex = dayIndex
        addEventSlotIndex = slotIndex
        showAddEventSheet = true
    }

    func showAddEventFromButton() {
        for di in calendarDays.indices {
            for si in calendarDays[di].timeSlots.indices {
                if calendarDays[di].timeSlots[si].event == nil {
                    showAddEvent(dayIndex: di, slotIndex: si); return
                }
            }
        }
        if !calendarDays.isEmpty && !calendarDays[0].timeSlots.isEmpty {
            showAddEvent(dayIndex: 0, slotIndex: 0)
        }
    }

    func addEvent(dayIndex: Int, slotIndex: Int, title: String, tagColorHex: UInt) {
        guard dayIndex < currentWeekDates.count,
              dayIndex < calendarDays.count,
              slotIndex < calendarDays[dayIndex].timeSlots.count else { return }
        let slot = calendarDays[dayIndex].timeSlots[slotIndex]
        let item = CDCalendarEventItem(context: context)
        item.title = title
        item.tagColorHex = Int64(tagColorHex)
        item.date = Self.isoDateString(from: currentWeekDates[dayIndex])
        item.timeSlot = slot.time
        save()
        refreshCalendarEvents()
        showAddEventSheet = false
    }

    func removeEvent(dayIndex: Int, slotIndex: Int) {
        guard dayIndex < currentWeekDates.count,
              dayIndex < calendarDays.count,
              slotIndex < calendarDays[dayIndex].timeSlots.count,
              calendarDays[dayIndex].timeSlots[slotIndex].event != nil else { return }
        let dateStr = Self.isoDateString(from: currentWeekDates[dayIndex])
        let time = calendarDays[dayIndex].timeSlots[slotIndex].time
        if let entity = cachedEventEntities.first(where: { $0.date == dateStr && $0.timeSlot == time }) {
            context.delete(entity)
            save()
            refreshCalendarEvents()
        }
    }

    func showEditEvent(dayIndex: Int, slotIndex: Int) {
        guard dayIndex < calendarDays.count,
              slotIndex < calendarDays[dayIndex].timeSlots.count,
              let event = calendarDays[dayIndex].timeSlots[slotIndex].event else { return }
        editEventData = EditEventWrapper(dayIndex: dayIndex, slotIndex: slotIndex, event: event)
    }

    func editEvent(dayIndex: Int, slotIndex: Int, title: String, tagColorHex: UInt) {
        guard dayIndex < currentWeekDates.count,
              dayIndex < calendarDays.count,
              slotIndex < calendarDays[dayIndex].timeSlots.count else { return }
        let dateStr = Self.isoDateString(from: currentWeekDates[dayIndex])
        let time = calendarDays[dayIndex].timeSlots[slotIndex].time
        if let entity = cachedEventEntities.first(where: { $0.date == dateStr && $0.timeSlot == time }) {
            entity.title = title
            entity.tagColorHex = Int64(tagColorHex)
            save()
            refreshCalendarEvents()
        }
        editEventData = nil
    }

    private func refreshCalendarEvents() {
        guard !currentWeekDates.isEmpty else { return }
        let startDate = Self.isoDateString(from: currentWeekDates.first!)
        let endDate = Self.isoDateString(from: currentWeekDates.last!)
        let request = CDCalendarEventItem.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date <= %@", startDate, endDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDCalendarEventItem.date, ascending: true)]
        cachedEventEntities = (try? context.fetch(request)) ?? []
        applyEventsToCalendarDays()
    }

    // MARK: - Calendar Generation

    private func generateCalendarDays(for baseDate: Date) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        guard let range = cal.range(of: .day, in: .month, for: baseDate),
              let firstDay = cal.date(from: cal.dateComponents([.year, .month], from: baseDate)) else { return }

        var allWeekdays: [Date] = []
        for day in range {
            if let date = cal.date(byAdding: .day, value: day - 1, to: firstDay) {
                let wd = cal.component(.weekday, from: date)
                if wd != 1 && wd != 7 { allWeekdays.append(date) }
            }
        }

        let weeks = allWeekdays.chunked(into: 5)
        totalWeeks = weeks.count
        let safeOffset = min(max(weekOffset, 0), max(weeks.count - 1, 0))
        weekOffset = safeOffset
        let currentWeek = safeOffset < weeks.count ? weeks[safeOffset] : []
        currentWeekDates = currentWeek

        let dayFmt = DateFormatter(); dayFmt.dateFormat = "EEEE"
        let monthFmt = DateFormatter(); monthFmt.dateFormat = "MMM"

        var days: [CalendarDay] = []
        for (i, date) in currentWeek.enumerated() {
            let hours = generateTimeSlotLabels(for: date, today: today, calendar: cal)
            days.append(CalendarDay(
                dayOfWeek: dayFmt.string(from: date),
                dayNumber: cal.component(.day, from: date),
                month: monthFmt.string(from: date).uppercased(),
                backgroundColor: Self.dayColors[i % Self.dayColors.count],
                timeSlots: hours.map { TimeSlot(time: $0) },
                isToday: cal.startOfDay(for: date) == today
            ))
        }
        calendarDays = days
        refreshCalendarEvents()
    }

    private func applyEventsToCalendarDays() {
        var days = calendarDays
        for di in days.indices {
            guard di < currentWeekDates.count else { continue }
            let dateStr = Self.isoDateString(from: currentWeekDates[di])
            var slots = days[di].timeSlots
            for si in slots.indices {
                if let entity = cachedEventEntities.first(where: { $0.date == dateStr && $0.timeSlot == slots[si].time }) {
                    slots[si] = TimeSlot(time: slots[si].time, event: CalendarEvent(
                        id: entity.objectID.hash,
                        title: entity.title,
                        tagColor: entity.tagColor
                    ))
                } else {
                    slots[si] = TimeSlot(time: slots[si].time)
                }
            }
            days[di] = CalendarDay(dayOfWeek: days[di].dayOfWeek, dayNumber: days[di].dayNumber, month: days[di].month, backgroundColor: days[di].backgroundColor, timeSlots: slots, isToday: days[di].isToday)
        }
        calendarDays = days
    }

    private func generateTimeSlotLabels(for date: Date, today: Date, calendar: Calendar) -> [String] {
        let isToday = calendar.isDate(date, inSameDayAs: today)
        let startHour = isToday ? max(6, min(18, calendar.component(.hour, from: Date()) - 2)) : 8
        return (0..<6).map { offset in
            let h = startHour + offset
            switch h {
            case 0, 24: return "12 am"
            case 1..<12: return "\(h) am"
            case 12: return "12 pm"
            default: return "\(h - 12) pm"
            }
        }
    }

    // MARK: - Helpers

    private func save() { try? context.save() }

    private func managedObject<T: NSManagedObject>(for uriString: String, type: T.Type) -> T? {
        guard let url = URL(string: uriString),
              let objectID = context.persistentStoreCoordinator?.managedObjectID(forURIRepresentation: url) else { return nil }
        return try? context.existingObject(with: objectID) as? T
    }

    static func buildDateInfo() -> DateInfo {
        let now = Date()
        let cal = Calendar.current
        let dayFmt = DateFormatter(); dayFmt.dateFormat = "EEEE"
        let monthFmt = DateFormatter(); monthFmt.dateFormat = "MMM"
        let timeFmt = DateFormatter(); timeFmt.dateFormat = "h:mm a"; timeFmt.locale = Locale(identifier: "en_US")

        let day = cal.component(.day, from: now)
        let month = cal.component(.month, from: now)

        let localZone = TimeZone.current
        let localCity = localZone.identifier.components(separatedBy: "/").last?.replacingOccurrences(of: "_", with: " ") ?? "Local"

        timeFmt.timeZone = localZone
        let localTime = timeFmt.string(from: now)
        timeFmt.timeZone = TimeZone(identifier: "America/New_York")
        let nyTime = timeFmt.string(from: now)
        timeFmt.timeZone = TimeZone(identifier: "Europe/London")
        let ukTime = timeFmt.string(from: now)

        return DateInfo(
            dayOfWeek: dayFmt.string(from: now),
            dateFormatted: "\(day).\(String(format: "%02d", month))",
            month: monthFmt.string(from: now).uppercased(),
            dayNumber: day,
            localTime: localTime, localCity: localCity,
            timeZone1Time: nyTime, timeZone1City: "New York",
            timeZone2Time: ukTime, timeZone2City: "United Kingdom"
        )
    }

    static func getWeekOffsetForDate(_ date: Date) -> Int {
        let cal = Calendar.current
        guard let firstOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: date)),
              let range = cal.range(of: .day, in: .month, for: date) else { return 0 }
        var allWeekdays: [Date] = []
        for day in range {
            if let d = cal.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                let wd = cal.component(.weekday, from: d)
                if wd != 1 && wd != 7 { allWeekdays.append(d) }
            }
        }
        let weeks = allWeekdays.chunked(into: 5)
        let todayStart = cal.startOfDay(for: date)
        for (idx, week) in weeks.enumerated() {
            if week.contains(where: { cal.startOfDay(for: $0) == todayStart }) { return idx }
        }
        return 0
    }

    static func isoDateString(from date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: date)
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}
