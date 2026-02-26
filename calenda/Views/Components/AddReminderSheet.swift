import SwiftUI

struct AddReminderSheet: View {
    let onDismiss: () -> Void; let onAddReminder: (String, String) -> Void
    @State private var title = ""; @State private var time: String

    init(onDismiss: @escaping () -> Void, onAddReminder: @escaping (String, String) -> Void) {
        self.onDismiss = onDismiss; self.onAddReminder = onAddReminder
        let now = Date(); let cal = Calendar.current
        let minute = cal.component(.minute, from: now)
        let rounded = ((minute + 14) / 15) * 15
        var rd = now
        if rounded >= 60 {
            rd = cal.date(byAdding: .hour, value: 1, to: now) ?? now
            rd = cal.date(bySetting: .minute, value: 0, of: rd) ?? rd
        } else { rd = cal.date(bySetting: .minute, value: rounded, of: now) ?? now }
        let f = DateFormatter(); f.dateFormat = "h:mm a"; f.locale = Locale(identifier: "en_US")
        _time = State(initialValue: f.string(from: rd))
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && !time.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("New Reminder").font(.system(size: 22, weight: .bold)).foregroundColor(AppColors.darkText)
                Spacer().frame(height: 20)
                CalendaTextField(label: "Reminder", placeholder: "e.g. Review project docs", text: $title)
                Spacer().frame(height: 12)
                CalendaTextField(label: "Time", placeholder: "2:00 PM", text: $time)
                Spacer().frame(height: 24)
                HStack {
                    Spacer()
                    Button("Cancel") { onDismiss() }.font(.system(size: 14, weight: .medium)).foregroundColor(AppColors.subtleGray).padding(.horizontal, 16).padding(.vertical, 10)
                    Spacer().frame(width: 8)
                    Button("Add Reminder") { onAddReminder(title.trimmingCharacters(in: .whitespaces), time.trimmingCharacters(in: .whitespaces)) }
                        .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                        .padding(.horizontal, 24).padding(.vertical, 12)
                        .background(isValid ? AppColors.selectedPill : AppColors.subtleGray.opacity(0.3)).clipShape(Capsule()).disabled(!isValid)
                }
            }.padding(24)
        }.background(AppColors.backgroundCream)
    }
}
