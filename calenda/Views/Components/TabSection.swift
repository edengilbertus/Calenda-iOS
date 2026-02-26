import SwiftUI

struct TabSection: View {
    let selectedSubTab: Int
    let onSubTabSelected: (Int) -> Void

    var body: some View {
        HStack {
            Text("Todays tasks").font(.system(size: 18, weight: .bold)).foregroundColor(AppColors.darkText)
                .onTapGesture { onSubTabSelected(0) }
            Spacer()
            Text("Reminders").font(.system(size: 14, weight: .semibold)).foregroundColor(AppColors.darkText.opacity(0.8))
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(Color.white).clipShape(Capsule())
                .onTapGesture { onSubTabSelected(1) }
        }
    }
}
