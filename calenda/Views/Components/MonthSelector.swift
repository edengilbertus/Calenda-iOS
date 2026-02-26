import SwiftUI

struct MonthSelector: View {
    let previousMonth: String; let currentMonth: String; let nextMonth: String
    let onPreviousClick: () -> Void; let onNextClick: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            Text(previousMonth).font(.system(size: 16, weight: .medium)).foregroundColor(AppColors.monthInactive)
            Button(action: onPreviousClick) { Image(systemName: "chevron.left").foregroundColor(AppColors.monthActive) }.padding(.horizontal, 8)
            Text(currentMonth).font(.system(size: 18, weight: .bold)).foregroundColor(AppColors.monthActive)
            Button(action: onNextClick) { Image(systemName: "chevron.right").foregroundColor(AppColors.monthActive) }.padding(.horizontal, 8)
            Text(nextMonth).font(.system(size: 16, weight: .medium)).foregroundColor(AppColors.monthInactive)
            Spacer()
        }
    }
}
