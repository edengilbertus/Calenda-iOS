import SwiftUI

struct EditTaskSheet: View {
    let task: TaskDisplay
    let onDismiss: () -> Void
    let onSave: (String, String, String, Int, UInt) -> Void

    @State private var title: String
    @State private var startTime: String
    @State private var duration: Int
    @State private var selectedColorIndex: Int

    private let colorOptions = AppColors.taskColorOptions
    private let colorHexValues: [UInt] = [0xD4C07A, 0xA3AE94, 0xCFC5DD, 0xDBAEB8, 0xAACEC4, 0xE08B8B]
    private let durationOptions = [15, 25, 30, 45, 60]

    init(task: TaskDisplay, onDismiss: @escaping () -> Void, onSave: @escaping (String, String, String, Int, UInt) -> Void) {
        self.task = task; self.onDismiss = onDismiss; self.onSave = onSave
        _title = State(initialValue: task.title.replacingOccurrences(of: "\n", with: " "))
        _startTime = State(initialValue: task.startTime)
        _duration = State(initialValue: task.durationMinutes)
        let hv: [UInt] = [0xD4C07A, 0xA3AE94, 0xCFC5DD, 0xDBAEB8, 0xAACEC4, 0xE08B8B]
        _selectedColorIndex = State(initialValue: hv.firstIndex(of: task.cardColorHex) ?? 0)
    }

    private var endTime: String {
        let f = DateFormatter(); f.dateFormat = "h:mm a"; f.locale = Locale(identifier: "en_US")
        guard let p = f.date(from: startTime.trimmingCharacters(in: .whitespaces).uppercased()),
              let e = Calendar.current.date(byAdding: .minute, value: duration, to: p) else { return task.endTime }
        return f.string(from: e)
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && !startTime.isEmpty && !endTime.isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                titleSection
                timeSection
                durationSection
                colorSection
                buttonSection
            }
            .padding(24)
        }
        .background(AppColors.backgroundCream)
    }

    private var titleSection: some View {
        Group {
            Text("Edit Task").font(.system(size: 22, weight: .bold)).foregroundColor(AppColors.darkText)
            Spacer().frame(height: 20)
            CalendaTextField(label: "Task title", text: $title)
            Spacer().frame(height: 12)
            CalendaTextField(label: "Start time", text: $startTime)
        }
    }

    private var timeSection: some View {
        Group {
            Spacer().frame(height: 8)
            if !endTime.isEmpty {
                HStack {
                    Text("End time").font(.system(size: 14)).foregroundColor(AppColors.subtleGray)
                    Spacer()
                    Text(endTime).font(.system(size: 14, weight: .semibold)).foregroundColor(AppColors.darkText)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(AppColors.subtleGray.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 14))
            }
            Spacer().frame(height: 12)
        }
    }

    private var durationSection: some View {
        Group {
            Text("Duration (min)").font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
            Spacer().frame(height: 6)
            HStack(spacing: 8) {
                ForEach(durationOptions, id: \.self) { d in
                    let sel = d == duration
                    Text("\(d)").font(.system(size: 12, weight: .medium)).foregroundColor(sel ? .white : AppColors.darkText)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(sel ? AppColors.selectedPill : Color.clear).clipShape(Capsule())
                        .overlay(Capsule().stroke(sel ? AppColors.selectedPill : AppColors.subtleGray.opacity(0.3), lineWidth: 1))
                        .onTapGesture { duration = d }
                }
            }
            Spacer().frame(height: 16)
        }
    }

    private var colorSection: some View {
        Group {
            Text("Card color").font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
            Spacer().frame(height: 6)
            HStack(spacing: 10) {
                ForEach(Array(colorOptions.enumerated()), id: \.offset) { i, c in
                    Circle().fill(c).frame(width: 36, height: 36)
                        .overlay(i == selectedColorIndex ? Circle().stroke(AppColors.darkText, lineWidth: 3) : nil)
                        .onTapGesture { selectedColorIndex = i }
                }
            }
            Spacer().frame(height: 24)
        }
    }

    private var buttonSection: some View {
        HStack {
            Spacer()
            Button("Cancel") { onDismiss() }.font(.system(size: 14, weight: .medium)).foregroundColor(AppColors.subtleGray).padding(.horizontal, 16).padding(.vertical, 10)
            Spacer().frame(width: 8)
            Button("Save") { onSave(title, startTime, endTime, duration, colorHexValues[selectedColorIndex]) }
                .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(isValid ? AppColors.selectedPill : AppColors.subtleGray.opacity(0.3)).clipShape(Capsule()).disabled(!isValid)
        }
    }
}
