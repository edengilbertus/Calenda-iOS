import SwiftUI

struct TaskCard: View {
    let task: TaskDisplay
    var onDelete: (() -> Void)?
    var onEdit: (() -> Void)?

    @State private var offset: CGFloat = 0

    var body: some View {
        ZStack {
            if onDelete != nil {
                HStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "trash").foregroundColor(.white)
                        Text("Delete").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                    }
                    .padding(.trailing, 24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.red)
                .clipShape(RoundedRectangle(cornerRadius: 32))
            }

            taskContent
                .offset(x: offset)
                .gesture(
                    onDelete != nil
                    ? DragGesture()
                        .onChanged { v in if v.translation.width < 0 { offset = v.translation.width } }
                        .onEnded { v in
                            if v.translation.width < -100 {
                                withAnimation { offset = -400 }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onDelete?() }
                            } else {
                                withAnimation { offset = 0 }
                            }
                        }
                    : nil
                )
        }
    }

    private var taskContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text(task.title)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(AppColors.darkText)
                    .lineSpacing(4)
                Spacer()
                AvatarGroup(count: task.avatarCount, avatarSize: 34)
            }
            Spacer().frame(height: 32)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.startTime).font(.system(size: 20)).foregroundColor(AppColors.darkText.opacity(0.8))
                    Text("Start").font(.system(size: 12)).foregroundColor(AppColors.darkText.opacity(0.6))
                }
                Spacer()
                Text("\(task.durationMinutes) Min")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Color.black.opacity(0.8))
                    .clipShape(Capsule())
                Spacer().frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.endTime).font(.system(size: 20)).foregroundColor(AppColors.darkText.opacity(0.8))
                    Text("End").font(.system(size: 12)).foregroundColor(AppColors.darkText.opacity(0.6))
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(task.cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        .contentShape(RoundedRectangle(cornerRadius: 32))
        .onTapGesture { onEdit?() }
    }
}
