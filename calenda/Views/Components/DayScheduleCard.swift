import SwiftUI

struct DayScheduleCard: View {
    let day: CalendarDay
    var onTimeSlotClick: (Int) -> Void = { _ in }
    var onRemoveEvent: (Int) -> Void = { _ in }
    var onEditEvent: (Int) -> Void = { _ in }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(day.dayOfWeek).font(.system(size: 12, weight: .medium)).foregroundColor(AppColors.darkText.opacity(0.7))
                    if day.isToday { Circle().fill(AppColors.darkText).frame(width: 6, height: 6) }
                }
                Text("\(day.dayNumber)").font(.system(size: 48, weight: .bold)).foregroundColor(AppColors.darkText).lineLimit(1)
                Text(day.month).font(.system(size: 20, weight: .bold)).foregroundColor(AppColors.darkText.opacity(0.7))
            }.frame(width: 80, alignment: .leading)

            Rectangle().fill(Color.black.opacity(0.1)).frame(width: 1).padding(.horizontal, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(day.timeSlots.enumerated()), id: \.element.id) { si, ts in
                        TimeSlotItem(timeSlot: ts, onClick: { onTimeSlotClick(si) }, onLongPress: { onRemoveEvent(si) }, onEventTap: { onEditEvent(si) })
                    }
                }
            }
        }
        .frame(minHeight: 120)
        .padding(16)
        .background(day.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            day.isToday ? RoundedRectangle(cornerRadius: 24).stroke(AppColors.darkText, lineWidth: 2) : nil
        )
    }
}
