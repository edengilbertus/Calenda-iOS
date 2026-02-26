import SwiftUI

struct CalendarScreen: View {
    let calendarDays: [CalendarDay]
    let onTabSelected: (Int) -> Void
    let onAddClick: () -> Void
    let onPreviousMonth: () -> Void
    let onNextMonth: () -> Void
    let previousMonthLabel: String
    let currentMonthLabel: String
    let nextMonthLabel: String
    let weekLabel: String
    let onPreviousWeek: () -> Void
    let onNextWeek: () -> Void
    let canGoPreviousWeek: Bool
    let canGoNextWeek: Bool
    let onTimeSlotClick: (Int, Int) -> Void
    let onRemoveEvent: (Int, Int) -> Void
    let onEditEvent: (Int, Int) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 16)
                headerBar
                Spacer().frame(height: 24)

                MonthSelector(
                    previousMonth: previousMonthLabel,
                    currentMonth: currentMonthLabel,
                    nextMonth: nextMonthLabel,
                    onPreviousClick: onPreviousMonth,
                    onNextClick: onNextMonth
                )
                Spacer().frame(height: 8)

                HStack(spacing: 0) {
                    Button(action: onPreviousWeek) {
                        Image(systemName: "chevron.left").font(.system(size: 14))
                            .foregroundColor(canGoPreviousWeek ? .black : AppColors.subtleGray.opacity(0.3))
                    }.disabled(!canGoPreviousWeek)

                    Text(weekLabel)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.subtleGray)
                        .padding(.horizontal, 12)

                    Button(action: onNextWeek) {
                        Image(systemName: "chevron.right").font(.system(size: 14))
                            .foregroundColor(canGoNextWeek ? .black : AppColors.subtleGray.opacity(0.3))
                    }.disabled(!canGoNextWeek)
                }

                Spacer().frame(height: 16)

                if calendarDays.isEmpty {
                    Text("No weekdays this week")
                        .font(.system(size: 14)).foregroundColor(AppColors.subtleGray)
                        .frame(maxWidth: .infinity).padding(.vertical, 48)
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(calendarDays.enumerated()), id: \.element.id) { dayIndex, day in
                            DayScheduleCard(
                                day: day,
                                onTimeSlotClick: { onTimeSlotClick(dayIndex, $0) },
                                onRemoveEvent: { onRemoveEvent(dayIndex, $0) },
                                onEditEvent: { onEditEvent(dayIndex, $0) }
                            )
                        }
                    }
                }
                Spacer().frame(height: 32)
            }
            .padding(.horizontal, 20)
        }
        .background(AppColors.backgroundCream)
    }

    private var headerBar: some View {
        HStack {
            HStack(spacing: 8) {
                Text("Today")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 24).padding(.vertical, 12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture { onTabSelected(0) }

                Text("Calender")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24).padding(.vertical, 12)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture { onTabSelected(1) }
            }
            Spacer()
            Button(action: onAddClick) {
                Image(systemName: "plus").foregroundColor(.black)
                    .frame(width: 48, height: 48)
                    .background(AppColors.addButtonBg)
                    .clipShape(Circle())
            }
        }
    }
}
