//
//  FirstDoseSheet.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/3/26.
//

import SwiftUI

struct FirstDoseSheet: View {
    let medName: String
    let intervalHours: Int
    let maxDose: Int
    
    @Binding var firstDoseDate: Date
    let onConfirm: ([Int], [Date], Bool, Bool) -> Void
    let onCancel: () -> Void
    
    @State private var selectedDays: Set<Int> = [0, 1, 2, 3, 4, 5, 6]
    @State private var scheduleTimes: [Date] = [Date()]
    
    @State private var hasLimit: Bool = true
    @State private var allowShift: Bool = true
    
    let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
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
    
    var doseLimitWarning: String? {
        guard hasLimit && maxDose > 0 else { return nil }
        if scheduleTimes.count > maxDose {
            return "You have \(scheduleTimes.count) doses scheduled but the daily limit for \(medName) is \(maxDose)."
        }
        return nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Medication Info
                Section {
                    HStack {
                        Image(systemName: "pill.fill")
                            .foregroundColor(.blue)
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
                Section(header: Text("Schedule Days").appFont(weight: .semibold),
                        footer: Text(frequencyLabel(for: Array(selectedDays)))
                        .appFont()
                        .foregroundColor(.blue)) {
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
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
                                            .foregroundColor(isSelected ? .blue : .primary)
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                }
                
                // Dose Times
                Section(header: Text("Dose Times").appFont(weight: .semibold)) {
                    ForEach(scheduleTimes.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: "clock").foregroundColor(.blue)
                            DatePicker("Dose \(index + 1)", selection: $scheduleTimes[index], displayedComponents: .hourAndMinute).appFont()
                        }
                    }
                    .onDelete {offsets in
                        if scheduleTimes.count > 1 {
                            scheduleTimes.remove(atOffsets: offsets)
                        }
                    }
                    
                    Button {
                        let lastTime = scheduleTimes.last ?? Date()
                        let nextTime = lastTime.addingTimeInterval(Double(intervalHours) * 3600)
                        scheduleTimes.append(nextTime)
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                            Text("Add Dose Time")
                                .appFont(weight: .semibold)
                                .foregroundColor(.blue)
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
                        selection: $firstDoseDate,
                        displayedComponents: .date
                    )
                    .appFont()
                }
                Section(header: Text("Preferences").appFont(weight: .semibold),) {
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Daily Limit", isOn: $hasLimit)
                            .appFont()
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
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Allow Schedule Shifting", isOn: $allowShift)
                            .appFont()
                        Text("If you take a dose early or late, you'll be asked if you'd like to shift your future scheduled times to match.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let firstTime = scheduleTimes.sorted().first {
                            let calender = Calendar.current
                            let timeComponents = calender.dateComponents([.hour, .minute], from: firstTime)
                            var dateComponents = calender.dateComponents([.year, .month, .day], from: firstDoseDate)
                            dateComponents.minute = timeComponents.minute
                            if let combined = calender.date(from: dateComponents) {
                                firstDoseDate = combined
                            }
                        }
                        onConfirm(Array(selectedDays), scheduleTimes, hasLimit, allowShift)
                    }
                    .appFont(weight: .bold)
                    .disabled(doseLimitWarning != nil || selectedDays.isEmpty)
                }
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
    FirstDoseSheet(
        medName: "Tylenol",
        intervalHours: 4,
        maxDose: 6,
        firstDoseDate: .constant(Date()),
        onConfirm: {_, _ , _, _ in},
        onCancel: {}
    )
    .environmentObject(FontManager())
}
