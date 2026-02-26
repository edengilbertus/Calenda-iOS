import SwiftUI

struct TodayScreen: View {
    let tasks: [TaskDisplay]
    let reminders: [ReminderDisplay]
    let selectedSubTab: Int
    let onSubTabSelected: (Int) -> Void
    let onTabSelected: (Int) -> Void
    let onAddClick: () -> Void
    let onDeleteTask: (TaskDisplay) -> Void
    let onEditTask: (TaskDisplay) -> Void
    let onToggleReminder: (ReminderDisplay) -> Void
    let onDeleteReminder: (ReminderDisplay) -> Void
    let dateInfo: DateInfo

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: 16)
                    headerBar
                    Spacer().frame(height: 24)
                    DateHeader(
                        dayOfWeek: dateInfo.dayOfWeek,
                        dateFormatted: dateInfo.dateFormatted,
                        month: dateInfo.month,
                        localTime: dateInfo.localTime,
                        localCity: dateInfo.localCity,
                        timeZone1Time: dateInfo.timeZone1Time,
                        timeZone1City: dateInfo.timeZone1City,
                        timeZone2Time: dateInfo.timeZone2Time,
                        timeZone2City: dateInfo.timeZone2City
                    )
                    Spacer()
                }
                .padding(.horizontal, 20)

                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(AppColors.subtleGray.opacity(0.4))
                        .frame(width: 40, height: 4)
                        .padding(.top, 12)
                        .padding(.bottom, 4)

                    ScrollView {
                        VStack(spacing: 0) {
                            TabSection(selectedSubTab: selectedSubTab, onSubTabSelected: onSubTabSelected)
                            Spacer().frame(height: 20)
                            sheetContent
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                    }
                }
                .frame(height: geometry.size.height - 280)
                .frame(maxWidth: .infinity)
                .background(.white)
                .clipShape(TopRoundedRectangle(radius: 28))
                .shadow(color: .black.opacity(0.08), radius: 10, y: -4)
            }
        }
        .background(AppColors.backgroundCream)
    }

    private var headerBar: some View {
        HStack {
            HStack(spacing: 8) {
                Text("Today")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24).padding(.vertical, 12)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture { onTabSelected(0) }

                Text("Calender")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 24).padding(.vertical, 12)
                    .background(Color.white)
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

    @ViewBuilder
    private var sheetContent: some View {
        switch selectedSubTab {
        case 0:
            if tasks.isEmpty {
                Text("No tasks yet. Tap + to add one.")
                    .font(.system(size: 14)).foregroundColor(AppColors.subtleGray)
                    .frame(maxWidth: .infinity).padding(.vertical, 32)
            } else {
                VStack(spacing: 12) {
                    ForEach(tasks) { task in
                        TaskCard(task: task, onDelete: { onDeleteTask(task) }, onEdit: { onEditTask(task) })
                    }
                }
            }
        case 1:
            if reminders.isEmpty {
                Text("No reminders yet.")
                    .font(.system(size: 14)).foregroundColor(AppColors.subtleGray)
                    .frame(maxWidth: .infinity).padding(.vertical, 32)
            } else {
                VStack(spacing: 8) {
                    ForEach(reminders) { reminder in
                        ReminderCard(reminder: reminder, onToggle: { onToggleReminder(reminder) }, onDelete: { onDeleteReminder(reminder) })
                    }
                }
            }
        default: EmptyView()
        }
    }
}
