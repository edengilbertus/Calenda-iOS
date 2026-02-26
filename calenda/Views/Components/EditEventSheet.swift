import SwiftUI

struct EditEventSheet: View {
    let event: CalendarEvent; let timeSlotLabel: String; let onDismiss: () -> Void; let onSave: (String, UInt) -> Void
    @State private var title: String; @State private var selectedColorIndex: Int
    private let opts = AppColors.tagColorOptions
    private let hexes: [UInt] = [0x4A3E5C, 0x8B7496, 0x7A9B6D]

    init(event: CalendarEvent, timeSlotLabel: String, onDismiss: @escaping () -> Void, onSave: @escaping (String, UInt) -> Void) {
        self.event = event; self.timeSlotLabel = timeSlotLabel; self.onDismiss = onDismiss; self.onSave = onSave
        _title = State(initialValue: event.title)
        var idx = 0
        for (i, c) in AppColors.tagColorOptions.enumerated() { if c == event.tagColor { idx = i; break } }
        _selectedColorIndex = State(initialValue: idx)
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    Text("Edit Event").font(.system(size: 22, weight: .bold)).foregroundColor(AppColors.darkText)
                    Spacer().frame(height: 4)
                    Text("at \(timeSlotLabel)").font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
                    Spacer().frame(height: 20)
                    CalendaTextField(label: "Event title", placeholder: "e.g. Meeting", text: $title)
                }
                Group {
                    Spacer().frame(height: 16)
                    Text("Tag color").font(.system(size: 12)).foregroundColor(AppColors.subtleGray)
                    Spacer().frame(height: 8)
                    HStack(spacing: 10) {
                        ForEach(Array(opts.enumerated()), id: \.offset) { i, c in
                            Circle().fill(c).frame(width: 36, height: 36)
                                .overlay(i == selectedColorIndex ? Circle().stroke(AppColors.darkText, lineWidth: 3) : nil)
                                .onTapGesture { selectedColorIndex = i }
                        }
                    }
                    Spacer().frame(height: 24)
                }
                HStack {
                    Spacer()
                    Button("Cancel") { onDismiss() }.font(.system(size: 14, weight: .medium)).foregroundColor(AppColors.subtleGray).padding(.horizontal, 16).padding(.vertical, 10)
                    Spacer().frame(width: 8)
                    Button("Save") { onSave(title, hexes[selectedColorIndex]) }
                        .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                        .padding(.horizontal, 24).padding(.vertical, 12)
                        .background(isValid ? AppColors.selectedPill : AppColors.subtleGray.opacity(0.3)).clipShape(Capsule()).disabled(!isValid)
                }
            }.padding(24)
        }.background(AppColors.backgroundCream)
    }
}
