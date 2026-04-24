//
//  EditScheduleSheet.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/10/26.
//

import SwiftUI
import SwiftData

struct EditScheduleSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var activeMed: ActiveMedication
    
    @State private var selectedDays: Set<Int>
    @State private var scheduleTimes: [Date]
    @State private var hasLimit: Bool
    @State private var allowShift: Bool
    
    let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    init(activeMed: ActiveMedication) {
        self.activeMed = activeMed
        _selectedDays = State(initialValue: Set(activeMed.scheduleDays))
        _scheduleTimes = State(initialValue: activeMed.scheduleTimes.isEmpty ? [Date()] : activeMed.scheduleTimes)
        _hasLimit = State(initialValue: activeMed.hasLimit)
        _allowShift = State(initialValue: activeMed.allowShift)
    }
    
    var intervalWarning: String? {
        guard scheduleTimes.count > 1 else { return nil }
        let sorted = scheduleTimes.sorted()
        for i in 0..<sorted.count - 1 {
            let gap = sorted[i + 1].timeIntervalSince(sorted[i]) / 3600
            if gap < Double(activeMed.intervalHours) {
                let gapFormatted = String(format: "%.1f", gap)
                return "Some doses are only \(gapFormatted)h apart. \(activeMed.name) requires at least \(activeMed.intervalHours)h between doses."
            }
        }
        return nil
    }
    
    var doseLimitWarning: String? {
        guard hasLimit && activeMed.maxDose > 0 else { return nil }
        if scheduleTimes.count > activeMed.maxDose {
            return "You have \(scheduleTimes.count) doses scheduled but the daily limit for \(activeMed.name) is \(activeMed.maxDose)."
        }
        return nil
    }
    
    private func widestDayWidth(font: UIFont = .systemFont(ofSize: 13)) -> CGFloat {
        let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let widths = days.map { ($0 as NSString).size(withAttributes: [.font: font]).width }
        return (widths.max() ?? 0) + 24   // + padding for the chip
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Medication Info
                Section {
                    HStack {
                        Image(systemName: "pill.fill")
                            .foregroundColor(.accentColor)
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(activeMed.name)
                                .appFont(weight: .semibold)
                            Text("Every \(activeMed.intervalHours) hours")
                                .appFont()
                                .foregroundColor(.secondary)
                            if activeMed.maxDose > 0 {
                                Text("Max \(activeMed.maxDose) doses per day")
                                    .appFont()
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Frequency Picker
                Section {
                    let dayWidth = widestDayWidth(font: UIFont.systemFont(ofSize: 24))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(0..<7) { index in
                                let isSelected = selectedDays.contains(index)
                                Button {
                                    if isSelected && selectedDays.count > 1 {
                                        selectedDays.remove(index)
                                    } else if !isSelected {
                                        selectedDays.insert(index)
                                    }
                                } label: {
                                    Text(days[index])
                                        .appFont()
                                        .font(.caption)
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                        .frame(width: dayWidth)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(
                                                    isSelected
                                                    ? Color.accentColor.opacity(0.25)
                                                    : (colorScheme == .dark
                                                       ? Color(.secondarySystemBackground)
                                                       : Color(.systemGray6))
                                                )
                                        )
                                        .foregroundColor(isSelected ? .accentColor : .primary)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(
                                                    isSelected
                                                    ? Color.accentColor
                                                    : (colorScheme == .dark
                                                       ? Color.white.opacity(0.20)
                                                       : Color.gray.opacity(0.30)),
                                                    lineWidth: 1
                                                )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Schedule Days")
                        .appFont(weight: .semibold)
                } footer: {
                    Text(frequencyLabel(for: Array(selectedDays)))
                        .appFont()
                        .foregroundColor(.accentColor)
                }
                
                // Dose Times
                Section(header: Text("Dose Times").appFont(weight: .semibold)) {
                    ForEach(scheduleTimes.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.accentColor)
                            DatePicker(
                                "Dose \(index + 1)",
                                selection: $scheduleTimes[index],
                                displayedComponents: .hourAndMinute
                            )
                            .appFont()
                        }
                    }
                    .onDelete { offsets in
                        if scheduleTimes.count > 1 {
                            scheduleTimes.remove(atOffsets: offsets)
                        }
                    }
                    
                    Button {
                        let lastTime = scheduleTimes.last ?? Date()
                        let nextTime = lastTime.addingTimeInterval(Double(activeMed.intervalHours) * 3600)
                        scheduleTimes.append(nextTime)
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.accentColor)
                            Text("Add Dose Time")
                                .appFont(weight: .semibold)
                                .foregroundColor(.accentColor)
                        }
                    }
                    .disabled(hasLimit && activeMed.maxDose > 0 && scheduleTimes.count >= activeMed.maxDose)
                }
                
                // Warnings
                if let intervalWarn = intervalWarning {
                    Section {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.yellow)
                            Text(intervalWarn)
                                .appFont()
                        }
                    }
                }
                
                if let doseWarn = doseLimitWarning {
                    Section {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(doseWarn)
                                .appFont()
                        }
                    }
                }
                
                // Preferences
                Section(header: Text("Preferences").appFont(weight: .semibold)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Daily Limit", isOn: $hasLimit)
                            .appFont()
                            .tint(.accentColor)
                        Text("Restricts the number of doses you can schedule per day based on the recommended maximum.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if hasLimit {
                            HStack {
                                Text("Max doses per day")
                                    .appFont()
                                Spacer()
                                Text("\(activeMed.maxDose)")
                                    .appFont(weight: .semibold)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Allow Schedule Shifting", isOn: $allowShift)
                            .appFont()
                            .tint(.accentColor)
                        Text("If you take a dose early or late, you'll be asked if you'd like to shift your future scheduled times to match.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Edit Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSchedule()
                    }
                    .appFont(weight: .bold)
                    .disabled(doseLimitWarning != nil || selectedDays.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .appFont()
                }
            }
        }
    }
    
    private func saveSchedule() {
        activeMed.scheduleDays = Array(selectedDays)
        activeMed.scheduleTimes = scheduleTimes
        activeMed.hasLimit = hasLimit
        activeMed.allowShift = allowShift
        
        activeMed.nextDose = computeNextDose(
            from: Date(),
            scheduleDays: activeMed.scheduleDays,
            scheduleTimes: activeMed.scheduleTimes
        )
        
        do {
            try context.save()
            print("Schedule updated")
            NotificationManager.scheduleNotification(for: activeMed)
        } catch {
            print("Save failed: \(error)")
        }
        
        dismiss()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ActiveMedication.self, configurations: config)
    
    let med = ActiveMedication(
        name: "Tylenol",
        ingredient: ["Acetaminophen"],
        type: ["Pain", "Fever"],
        dosage: "500–1000 mg",
        intervalHours: 4,
        maxDose: 6,
        maxUnit: 3000,
        med_description: "Used for pain and fever relief.",
        scheduleDays: [0, 1, 2, 3, 4, 5, 6],
        scheduleTimes: [
            Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!,
            Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!
        ],
        nextDose: Date().addingTimeInterval(3600)
    )
    container.mainContext.insert(med)
    
    return EditScheduleSheet(activeMed: med)
        .modelContainer(container)
        .environmentObject(FontManager())
}
