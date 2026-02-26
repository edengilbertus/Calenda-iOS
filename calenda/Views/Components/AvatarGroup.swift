import SwiftUI

struct AvatarGroup: View {
    let count: Int
    var avatarSize: CGFloat = 32
    private let colors = [AppColors.avatarColor1, AppColors.avatarColor2, AppColors.avatarColor1]

    var body: some View {
        ZStack(alignment: .leading) {
            ForEach(0..<min(count, 3), id: \.self) { i in
                Circle().fill(colors[i % colors.count])
                    .frame(width: avatarSize, height: avatarSize)
                    .offset(x: CGFloat(i) * avatarSize * 0.6)
            }
        }
        .frame(width: avatarSize + CGFloat(min(count, 3) - 1) * avatarSize * 0.6, height: avatarSize)
    }
}
