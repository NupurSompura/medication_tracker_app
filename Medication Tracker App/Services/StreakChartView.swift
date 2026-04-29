//
//  StreakChartView.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/8/26.
//

import SwiftUI
import SwiftData
import Charts

// Weekly adherence chart showing taken vs. missed doses (Sun–Sat)
// Pulls MedicationLog entries from SwiftData and aggregates them by day
struct StreakChartView: View {
    // All dose logs for the user
    @Query private var logs: [MedicationLog]
    
    // Computes the Sunday of the current week
    var currentWeekSunday: Date {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysToSunday = weekday - 1
        return calendar.date(byAdding: .day, value: -daysToSunday, to: today) ?? today
    }
        
        // get Sun-Sat of that week
        var weekDays: [DayStreak] {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            
            return (0..<7).map { dayOffset in
                guard let day = calendar.date(byAdding: .day, value: dayOffset, to: currentWeekSunday) else {
                    return DayStreak(date: today, taken: 0, missed: 0, index: dayOffset)
                }
                
                // Logs that match this specific day
                let dayLogs = logs.filter {
                    calendar.isDate($0.scheduledTime, inSameDayAs: day)
                }
                
                let taken = dayLogs.filter { $0.wasTakenOnTime }.count
                let missed = dayLogs.filter { !$0.wasTakenOnTime }.count
                
                return DayStreak(date: day, taken: taken, missed: missed, index: dayOffset)
            }
        }
        
        // Total doses taken this week
        var totalTaken: Int {
            weekDays.reduce(0) { $0 + $1.taken }
        }
        
        // Total scheduled doses this week
        var totalScheduled: Int {
            weekDays.reduce(0) { $0 + $1.taken + $1.missed }
        }
        
        // Percentage of doses taken on time
        var streakPercent: Int {
            guard totalScheduled > 0 else { return 0 }
            return Int((Double(totalTaken) / Double(totalScheduled)) * 100)
        }
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Weekly Streak")
                    }
                    Spacer()
                    Text("\(streakPercent)% on time")
                        .foregroundColor(.secondary)
                }
                Spacer()
                
                // bar chart
                Chart {
                    ForEach(weekDays) { day in
                        // Green bar = taken doses
                        BarMark(
                            x: .value("Day", day.index),
                            y: .value("Taken", day.taken),
                            width: .fixed(28)
                        )
                        .foregroundStyle(Color.green)
                        .cornerRadius(4)
                        
                        // Red bar = missed doses
                        BarMark(
                            x: .value("Day", day.index),
                            y: .value("Missed", day.missed),
                            width: .fixed(28)
                        )
                        .foregroundStyle(Color.red)
                        .cornerRadius(4)
                    }
                }
                .chartYAxis(.hidden)
                // Center bars
                .chartXScale(domain: -0.5...6.5)
                .chartXAxis {
                    AxisMarks (preset: .aligned, values: weekDays.map { $0.index}) { value in
                        AxisValueLabel {
                            if let index = value.as(Int.self) {
                                let day = weekDays.first { $0.index == index }
                                Text(day?.dayLabel ?? "")
                                    .font(.caption)
                            }
                        }
                    }
                }
                .frame(height: 100)
                .padding(.bottom, 8)
                
                // Legend for the bar colors
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.green)
                            .frame(width: 12, height: 12)
                        Text("On Time")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.red)
                            .frame(width: 12, height: 12)
                        Text("Late")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    // Represents one day’s adherence summary for the chart
    struct DayStreak: Identifiable {
        let id = UUID()
        let date: Date
        let taken: Int
        let missed: Int
        let index: Int // 0 = Sun, 6 = Sat
        
        // Short weekday label (Sun, Mon, Tue, etc.)
        var dayLabel: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            return formatter.string(from: date)
        }
    }

#Preview("Filled Day Streaks") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: MedicationLog.self, configurations: config)
    
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let weekday = calendar.component(.weekday, from: today)
    let daysToSunday = weekday - 1
    let sunday = calendar.date(byAdding: .day, value: -daysToSunday, to: today)!
    
    let sampleData: [(dayOffset: Int, taken: Int, missed: Int)] = [
        (0, 2, 0),  // Sunday
        (1, 1, 1),  // Monday
        (2, 2, 0),  // Tuesday
        (3, 0, 2),  // Wednesday
        (4, 2, 0),  // Thursday
        (5, 1, 0),  // Friday
        (6, 1, 1),  // Saturday
    ]
    
    for data in sampleData {
        guard let day = calendar.date(byAdding: .day, value: data.dayOffset, to: sunday) else { continue }
        let scheduledTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        
        for _ in 0..<data.taken {
            let log = MedicationLog(
                medicationName: "Tylenol",
                scheduledTime: scheduledTime,
                takenTime: scheduledTime.addingTimeInterval(300),
                wasTakenOnTime: true
            )
            container.mainContext.insert(log)
        }
        
        for _ in 0..<data.missed {
            let log = MedicationLog(
                medicationName: "Advil",
                scheduledTime: scheduledTime,
                takenTime: scheduledTime.addingTimeInterval(7200),
                wasTakenOnTime: false
            )
            container.mainContext.insert(log)
        }
    }
    
    return ScrollView {
        StreakChartView()
            .padding()
    }
    .modelContainer(container)
    .environmentObject(FontManager())
}

#Preview {
    StreakChartView()
        .environmentObject(FontManager())
}
