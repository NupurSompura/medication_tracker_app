//
//  ScheduleSheet.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/3/26.
//

import SwiftUI

// Sheet for scheduling a medication when adding it to Active Meds
// Lets the user choose days, dose times, start date, and preferences
struct ScheduleSheet: View {
    let medName: String // Medication name being scheduled
    let intervalHours: Int // // Minimum hours between doses
    let maxDose: Int // Max doses per day (if any)
    
    @Binding var ScheduleDate: Date // First‑dose date selected by user
    
    // Callback closures for parent view
    let onConfirm: ([Int], [Date], Bool, Bool) -> Void
    let onCancel: () -> Void
    
    // Default: every day, one time
    @State private var selectedDays: Set<Int> = [0, 1, 2, 3, 4, 5, 6]
    @State private var scheduleTimes: [Date] = [Date()]
    
    @State private var hasLimit: Bool = true
    @State private var allowShift: Bool = true
    
    @Environment(\.colorScheme) private var colorScheme
    
    let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    // Warning if times violate intervalHours
    var intervalWarning: String? {
        guard scheduleTimes.count > 1 else { return nil }
        let sorted = scheduleTimes.sorted()
        for i in 0..<sorted.count - 1 {
            let gap = sorted[i + 1].timeIntervalSince(sorted[i]) / 3600
            if gap < Double(intervalHours) {
                let gapFormatted = String(format: "%.1f", gap)
                return "Some doses are only \(gapFormatted)h apart. \(medName) requires at least \(intervalHours)h between doses"
            }
        }
        return nil
    }
    
    // Warning if user exceeds daily dose limit
    var doseLimitWarning: String? {
        guard hasLimit && maxDose > 0 else { return nil }
        if scheduleTimes.count > maxDose {
            return "You have \(scheduleTimes.count) doses scheduled but the daily limit for \(medName) is \(maxDose)."
        }
        return nil
    }
    
    // Computes width needed for day chips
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
                            Text(medName)
                                .appFont(weight: .semibold)
                            Text("Every \(intervalHours) hours")
                                .appFont()
                                .foregroundColor(.secondary)
                            if maxDose > 0 {
                                Text("Max \(maxDose) doses per day")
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
                                        .foregroundColor(isSelected ? Color.accentColor : .primary)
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
                    // Editable list of times
                    ForEach(scheduleTimes.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: "clock").foregroundColor(.accentColor)
                            DatePicker("Dose \(index + 1)", selection: $scheduleTimes[index], displayedComponents: .hourAndMinute).appFont()
                        }
                    }
                    .onDelete {offsets in
                        if scheduleTimes.count > 1 {
                            scheduleTimes.remove(atOffsets: offsets)
                        }
                    }
                    
                    // Add another dose time
                    Button {
                        let lastTime = scheduleTimes.last ?? Date()
                        let nextTime = lastTime.addingTimeInterval(Double(intervalHours) * 3600)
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
                    .disabled(hasLimit && maxDose > 0 && scheduleTimes.count >= maxDose)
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
                
                // Start Date
                Section(header: Text("Start Date").appFont(weight: .semibold)) {
                    DatePicker(
                        "First Dose Date",
                        selection: $ScheduleDate,
                        displayedComponents: .date
                    )
                    .appFont()
                }
                
                // Preferences
                Section(header: Text("Preferences").appFont(weight: .semibold),) {
                    VStack(alignment: .leading, spacing: 4) {
                        // Daily Limit Toggle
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
                                Text("\(maxDose)")
                                    .appFont(weight: .semibold)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // Allow schedule shifting toggle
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
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Confirm scheduling
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        // Align first dose date with first selected time
                        if let firstTime = scheduleTimes.sorted().first {
                            let calender = Calendar.current
                            let timeComponents = calender.dateComponents([.hour, .minute], from: firstTime)
                            var dateComponents = calender.dateComponents([.year, .month, .day], from: ScheduleDate)
                            dateComponents.minute = timeComponents.minute
                            if let combined = calender.date(from: dateComponents) {
                                ScheduleDate = combined
                            }
                        }
                        onConfirm(Array(selectedDays), scheduleTimes, hasLimit, allowShift)
                    }
                    .appFont(weight: .bold)
                    .disabled(doseLimitWarning != nil || selectedDays.isEmpty)
                }
                // Cancel Scheduling
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onCancel()
                    }
                    .appFont()
                }
            }
        }
    }
}

#Preview {
    ScheduleSheet(
        medName: "Tylenol",
        intervalHours: 4,
        maxDose: 6,
        ScheduleDate: .constant(Date()),
        onConfirm: {_, _ , _, _ in},
        onCancel: {}
    )
    .environmentObject(FontManager())
}
