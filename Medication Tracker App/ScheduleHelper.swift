//
//  ScheduleHelper.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/4/26.
//

import Foundation

// Computes the next scheduled dose time based on selected days and times
// Looks ahead up to 8 days to find the next valid dose that matches selected WeekDay and times
func computeNextDose(from now: Date, scheduleDays: [Int], scheduleTimes: [Date], skipping currentDose: Date? = nil) -> Date? {
    // Must have at least one day and one time
    guard !scheduleDays.isEmpty && !scheduleTimes.isEmpty else { return nil }
    
    let calendar = Calendar.current
    let sortedTimes = scheduleTimes.sorted()
    
    // look up to 8 days ahead to find the next scheduled dose
    for dayOffset in 0..<8 {
        guard let candidateDay = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
        
        // Convert weekday to 0–6 (Sun–Sat)
        let weekday = calendar.component(.weekday, from: candidateDay) - 1 // 0=Sun
        
        // Skip days not in the schedule
        guard scheduleDays.contains(weekday) else { continue }
        
        // Tries each scheduled time for this day
        for time in sortedTimes {
            let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
            
            // Build a full date for this day + time
            var components = calendar.dateComponents([.year, .month, .day], from: candidateDay)
            components.hour = timeComponents.hour
            components.minute = timeComponents.minute
            components.second = 0
            
            if let candidate = calendar.date(from: components) {
                // Skip if this is the same as the current dose being replaced
                if let skip = currentDose,
                   calendar.isDate(candidate, equalTo: skip, toGranularity: .minute) {
                    continue
                }
                // Skip past times for today
                if dayOffset == 0 && candidate <= now {
                    continue
                }
                return candidate
            }
        }
    }
    return nil
}

// automatically labels the pattern based on selected days
func frequencyLabel(for scheduleDays: [Int]) -> String {
    let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    if scheduleDays.count == 7 {
        return "Every Day"
    } else if scheduleDays.count == 1 {
        return "Once a Week"
    } else if scheduleDays.sorted() == [0, 2, 4, 6] || scheduleDays.sorted() == [1, 3, 5] {
        return "Every Other Day"
    } else if scheduleDays.sorted() == [1, 2, 3, 4, 5] {
        return "Weekdays Only"
    } else if scheduleDays.sorted() == [0, 6] {
        return "Weekends Only"
    } else {
        // Custom pattern
        return scheduleDays.sorted().map { days[$0] }.joined(separator: ", ")
    }
}
