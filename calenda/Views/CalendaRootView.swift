import SwiftUI

struct CalendaRootView: View {
    @ObservedObject var viewModel: CalendaViewModel

    var body: some View {
        ZStack {
            AppColors.backgroundCream.ignoresSafeArea()

            switch viewModel.selectedTab {
            case 0:
                TodayScreen(
                    tasks: viewModel.tasks,
                    reminders: viewModel.reminders,
                    selectedSubTab: viewModel.selectedSubTab,
                    onSubTabSelected: { viewModel.selectSubTab($0) },
                    onTabSelected: { viewModel.selectTab($0) },
                    onAddClick: {
                        if viewModel.selectedSubTab == 1 { viewModel.showAddReminder() }
                        else { viewModel.showAddTask() }
                    },
                    onDeleteTask: { viewModel.deleteTask($0) },
                    onEditTask: { viewModel.showEditTask($0) },
                    onToggleReminder: { viewModel.toggleReminder($0) },
                    onDeleteReminder: { viewModel.deleteReminder($0) },
                    dateInfo: viewModel.dateInfo
                )
            case 1:
                CalendarScreen(
                    calendarDays: viewModel.calendarDays,
                    onTabSelected: { viewModel.selectTab($0) },
                    onAddClick: { viewModel.showAddEventFromButton() },
                    onPreviousMonth: { viewModel.navigateMonth(forward: false) },
                    onNextMonth: { viewModel.navigateMonth(forward: true) },
                    previousMonthLabel: viewModel.getMonthLabel(offset: -1),
                    currentMonthLabel: viewModel.getMonthLabel(offset: 0),
                    nextMonthLabel: viewModel.getMonthLabel(offset: 1),
                    weekLabel: viewModel.getWeekLabel(),
                    onPreviousWeek: { viewModel.navigateWeek(forward: false) },
                    onNextWeek: { viewModel.navigateWeek(forward: true) },
                    canGoPreviousWeek: viewModel.weekOffset > 0,
                    canGoNextWeek: viewModel.weekOffset < viewModel.totalWeeks - 1,
                    onTimeSlotClick: { di, si in viewModel.showAddEvent(dayIndex: di, slotIndex: si) },
                    onRemoveEvent: { di, si in viewModel.removeEvent(dayIndex: di, slotIndex: si) },
                    onEditEvent: { di, si in viewModel.showEditEvent(dayIndex: di, slotIndex: si) }
                )
            default:
                EmptyView()
            }
        }
        .sheet(isPresented: $viewModel.showAddTaskSheet) {
            AddTaskSheet(
                onDismiss: { viewModel.showAddTaskSheet = false },
                onAddTask: { title, startTime, endTime, dur, _, hex in
                    viewModel.addTask(title: title, startTime: startTime, endTime: endTime, durationMinutes: dur, cardColorHex: hex)
                }
            )
        }
        .sheet(item: $viewModel.editingTask) { task in
            EditTaskSheet(
                task: task,
                onDismiss: { viewModel.editingTask = nil },
                onSave: { title, startTime, endTime, dur, hex in
                    viewModel.editTask(id: task.id, title: title, startTime: startTime, endTime: endTime, durationMinutes: dur, cardColorHex: hex)
                }
            )
        }
        .sheet(isPresented: $viewModel.showAddEventSheet) {
            let di = viewModel.addEventDayIndex
            let si = viewModel.addEventSlotIndex
            let label = viewModel.calendarDays.indices.contains(di)
                ? (viewModel.calendarDays[di].timeSlots.indices.contains(si) ? viewModel.calendarDays[di].timeSlots[si].time : "")
                : ""
            AddEventSheet(
                timeSlotLabel: label,
                onDismiss: { viewModel.showAddEventSheet = false },
                onAddEvent: { title, hex in viewModel.addEvent(dayIndex: di, slotIndex: si, title: title, tagColorHex: hex) }
            )
        }
        .sheet(item: $viewModel.editEventData) { wrapper in
            let label = viewModel.calendarDays.indices.contains(wrapper.dayIndex)
                ? (viewModel.calendarDays[wrapper.dayIndex].timeSlots.indices.contains(wrapper.slotIndex) ? viewModel.calendarDays[wrapper.dayIndex].timeSlots[wrapper.slotIndex].time : "")
                : ""
            EditEventSheet(
                event: wrapper.event,
                timeSlotLabel: label,
                onDismiss: { viewModel.editEventData = nil },
                onSave: { title, hex in viewModel.editEvent(dayIndex: wrapper.dayIndex, slotIndex: wrapper.slotIndex, title: title, tagColorHex: hex) }
            )
        }
        .sheet(isPresented: $viewModel.showAddReminderSheet) {
            AddReminderSheet(
                onDismiss: { viewModel.showAddReminderSheet = false },
                onAddReminder: { title, time in viewModel.addReminder(title: title, time: time) }
            )
        }
    }
}

struct EditEventWrapper: Identifiable {
    let id = UUID()
    let dayIndex: Int
    let slotIndex: Int
    let event: CalendarEvent
}
