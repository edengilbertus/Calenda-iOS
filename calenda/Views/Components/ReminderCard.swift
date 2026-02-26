import SwiftUI

struct ReminderCard: View {
    let reminder: ReminderDisplay
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(reminder.isCompleted ? AppColors.selectedPill : AppColors.subtleGray.opacity(0.3))
                .frame(width: 28, height: 28)
                .overlay(
                    Group {
                        if reminder.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(reminder.title)
                    .font(.system(size: 16, weight: .medium))
                    .strikethrough(reminder.isCompleted)
                    .foregroundColor(reminder.isCompleted ? AppColors.subtleGray : AppColors.darkText)
                Text(reminder.time)
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.subtleGray)
            }
            Spacer()
            Button(action: onDelete) {
                Image(systemName: "xmark").font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
            }.frame(width: 32, height: 32)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(AppColors.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .onTapGesture { onToggle() }
    }
}
