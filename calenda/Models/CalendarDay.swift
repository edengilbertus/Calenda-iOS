import SwiftUI

struct CalendarDay: Identifiable {
    let id = UUID()
    let dayOfWeek: String
    let dayNumber: Int
    let month: String
    let backgroundColor: Color
    var timeSlots: [TimeSlot]
    let isToday: Bool

    init(dayOfWeek: String, dayNumber: Int, month: String, backgroundColor: Color, timeSlots: [TimeSlot], isToday: Bool = false) {
        self.dayOfWeek = dayOfWeek
        self.dayNumber = dayNumber
        self.month = month
        self.backgroundColor = backgroundColor
        self.timeSlots = timeSlots
        self.isToday = isToday
    }
}

struct TimeSlot: Identifiable {
    let id = UUID()
    let time: String
    var event: CalendarEvent?

    init(time: String, event: CalendarEvent? = nil) {
        self.time = time
        self.event = event
    }
}

struct CalendarEvent: Identifiable {
    let id: Int
    let title: String
    let tagColor: Color

    init(id: Int = 0, title: String, tagColor: Color) {
        self.id = id
        self.title = title
        self.tagColor = tagColor
    }
}

struct DateInfo {
    let dayOfWeek: String
    let dateFormatted: String
    let month: String
    let dayNumber: Int
    let localTime: String
    let localCity: String
    let timeZone1Time: String
    let timeZone1City: String
    let timeZone2Time: String
    let timeZone2City: String
}

struct TaskDisplay: Identifiable {
    let id: String
    let title: String
    let avatarCount: Int
    let startTime: String
    let endTime: String
    let durationMinutes: Int
    let cardColor: Color
    let cardColorHex: UInt
}

struct ReminderDisplay: Identifiable {
    let id: String
    let title: String
    let time: String
    let isCompleted: Bool
}

struct TopRoundedRectangle: Shape {
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(center: CGPoint(x: rect.minX + radius, y: rect.minY + radius), radius: radius, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
