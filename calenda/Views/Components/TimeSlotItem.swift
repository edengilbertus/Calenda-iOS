import SwiftUI

struct TimeSlotItem: View {
    let timeSlot: TimeSlot
    var onClick: () -> Void = {}
    var onLongPress: () -> Void = {}
    var onEventTap: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            Text(timeSlot.time).font(.system(size: 11, weight: .medium)).foregroundColor(AppColors.subtleGray)
            Spacer().frame(height: 4)
            ZStack {
                Rectangle().fill(Color.black.opacity(0.1)).frame(width: 1)
                if let event = timeSlot.event {
                    EventTag(event: event)
                        .padding(.top, 8)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .onTapGesture { onEventTap() }
                        .onLongPressGesture { onLongPress() }
                } else {
                    VStack {
                        Spacer()
                        Button(action: onClick) {
                            Image(systemName: "plus").font(.system(size: 10)).foregroundColor(AppColors.subtleGray)
                                .frame(width: 28, height: 28)
                                .overlay(Circle().stroke(AppColors.subtleGray.opacity(0.5), lineWidth: 1))
                        }.padding(.bottom, 8)
                    }
                }
            }.frame(width: 40)
        }.padding(.horizontal, 4)
    }
}

private struct EventTag: View {
    let event: CalendarEvent
    var body: some View {
        Text(event.title).font(.system(size: 10, weight: .medium)).foregroundColor(.white).lineLimit(1)
            .padding(.horizontal, 8).padding(.vertical, 6)
            .background(event.tagColor).clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
