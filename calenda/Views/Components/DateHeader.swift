import SwiftUI

struct DateHeader: View {
    let dayOfWeek: String
    let dateFormatted: String
    let month: String
    let localTime: String
    let localCity: String
    let timeZone1Time: String
    let timeZone1City: String
    let timeZone2Time: String
    let timeZone2City: String

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(dayOfWeek).font(.system(size: 14)).foregroundColor(AppColors.darkText)
                Text(dateFormatted).font(.system(size: 64, weight: .bold)).foregroundColor(AppColors.darkText).lineLimit(1).minimumScaleFactor(0.5)
                Text(month).font(.system(size: 64, weight: .bold)).foregroundColor(AppColors.darkText.opacity(0.7))
            }
            Rectangle().fill(Color.black.opacity(0.1)).frame(width: 1).frame(maxHeight: 160).padding(.horizontal, 16)
            VStack(alignment: .leading, spacing: 16) {
                TimeZoneEntry(time: localTime, city: localCity, isLocal: true)
                TimeZoneEntry(time: timeZone1Time, city: timeZone1City)
                TimeZoneEntry(time: timeZone2Time, city: timeZone2City)
            }.padding(.vertical, 8)
        }
    }
}

private struct TimeZoneEntry: View {
    let time: String; let city: String; var isLocal: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(time).font(.system(size: isLocal ? 18 : 16, weight: .bold)).foregroundColor(AppColors.darkText)
            HStack(spacing: 4) {
                Text(city).font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
                if isLocal { Text("(You)").font(.system(size: 10, weight: .semibold)).foregroundColor(AppColors.darkText.opacity(0.5)) }
            }
        }
    }
}
