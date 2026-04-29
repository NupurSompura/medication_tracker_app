//
//  Dashboard.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/23/26.
//

import SwiftUI
import SwiftData
import Combine

// Main overview screen showing streaks, overdue meds, and meds due soon
struct Dashboard: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    // Live SwiftData query sorted by nextDose
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
    
    // Timer updates every 60 seconds to refresh due/overdue state
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    
    // for overdue meds
    // Filters meds whose nextDose is in the past
    var overdue: [ActiveMedication] {
        let now = Date()
        return activeMeds.filter { med in
            if let next = med.nextDose {
                return next < now
            }
            return false
        }
    }
    
    // filters medications that are due in the next hour
    var dueSoon: [ActiveMedication] {
        let now = Date()
        let oneHourFromNow = now.addingTimeInterval(3600)
        return activeMeds.filter { med in
            if let next = med.nextDose {
                return next > now && next <= oneHourFromNow
            }
            return false
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing:24) {
                        // Streak chart at top of dashboard
                        StreakChartView()
                            .padding(.top, 4)
                        
                        // Summary count of active medications
                        if !activeMeds.isEmpty {
                            Text("\(activeMeds.count) Medication\(activeMeds.count == 1 ? "" : "s") Active")
                                .appFont(weight: .bold)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 6)
                                .background (
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.accentColor.opacity(0.20))
                                )
                                .overlay (
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke (
                                            Color.accentColor.opacity(0.35),
                                            lineWidth: 1)
                                )
                                .foregroundColor(Color.accentColor)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 10)
                        }
                        
                        // if nothing is overdue or due soon (within the hour)
                        if dueSoon.isEmpty && overdue.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.largeTitle)
                                Text("You're all caught up!")
                                    .appFont(weight: .semibold)
                                Text("No medications due in the next hour.")
                                    .appFont()
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background (
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.accentColor.opacity(0.20))
                            )
                            .overlay (
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke (
                                        Color.accentColor.opacity(0.35),
                                        lineWidth: 1)
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)
                        } else {
                            // Overdue section
                            if !overdue.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .foregroundColor(.red)
                                        Text("Overdue")
                                            .appFont(weight: .semibold)
                                            .foregroundColor(.red)
                                    }
                                    ForEach(overdue) { med in
                                        NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                            DashboardCard(activeMed: med, color: .red)
                                        }
                                        .buttonStyle(.plain)
                                        .id(med.id.uuidString)
                                    }
                                }
                            }
                            // due soon section
                            if !dueSoon.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "clock.fill")
                                            .foregroundColor(.yellow)
                                        Text("Due Soon")
                                            .appFont(weight: .semibold)
                                            .foregroundColor(.secondary)
                                    }
                                    ForEach(dueSoon) { med in
                                        NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                            DashboardCard(activeMed: med, color: .yellow)
                                        }
                                        .buttonStyle(.plain)
                                        .id(med.id.uuidString)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                }
                .navigationTitle("Dashboard")
                .padding(.horizontal)
                .appFont(weight: .semibold)
                // Refresh every minute
                .onReceive(timer) { _ in
                    _ = activeMeds.count
                }
                // Scroll to medication when tapped from notification
                .onReceive(NotificationCenter.default.publisher(for: .TapMedicationNotification)) { notification in
                    if let medID = notification.userInfo?["medID"] as? String {
                        withAnimation {
                            proxy.scrollTo(medID, anchor: .center)
                        }
                    }
                }
            }
        }
    }
}

// structure for card of each active medications to show on the dashboard
// Compact card showing medication name, dosage, next dose, and actions.
struct DashboardCard: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var activeMed: ActiveMedication
    
    // Shift Tracker
    @State private var showShiftAlert: Bool = false
    @State private var shiftTime: Int = 0
    @State private var previousNextDose: Date? = nil
    
    @AppStorage("shiftThreshold") private var shiftThreshold: Int = 30
    
    // Undo Buffer
    @State private var showUndoBar: Bool = false
    @State private var showDeleteAlert: Bool = false
    @State private var undoProgress: Double = 0.0
    @State private var undoTimer: Timer? = nil
    @State private var pendingLive: ActiveMedication? = nil
    let undoDuration: Double = 2.0
    
    let color: Color
    
    // Background adapts to light/dark themes
    private var dynamicCardBackground: Color {
        if colorScheme == .dark {
            return Color(.secondarySystemBackground)
        } else {
            return color.opacity(0.20)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Medication Name
            Text(activeMed.name)
                .appFont(weight: .bold)
            
            // Dosage Text
            Text(activeMed.dosage)
                .appFont()
                .foregroundColor(.secondary)
            
            // Next dose indicator
            if let next = activeMed.nextDose {
                let now = Date()
                let calendar = Calendar.current
                let isToday = calendar.isDateInToday(next)
                if next < now {
                    Text("Overdue since \(next.formatted(date: .abbreviated, time: .shortened))")
                        .appFont(weight: .light)
                        .padding(6)
                        .border(Color.red, width: 2)
                        .cornerRadius(4)
                } else if isToday {
                    Text("Due at \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont(weight: .light)
                        .padding(6)
                        .border(Color.yellow, width: 2)
                        .cornerRadius(4)
                } else {
                    Text("Due \(next.formatted(date: .abbreviated, time: .shortened))")
                        .appFont(weight: .light)
                        .foregroundColor(.secondary)
                }
            }
            
            // Undo bar after tapping "Take"
            if showUndoBar {
                VStack(spacing: 6) {
                    // progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.systemGray5))
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(color)
                                .frame(width: geo.size.width * undoProgress, height: 6)
                                .animation(.linear(duration: 0.1), value: undoProgress)
                        }
                    }
                    .frame(height: 6)
                    
                    HStack {
                        Text("Recording Dose...")
                            .appFont()
                            .foregroundColor(.secondary)
                            .font(.caption)
                        Spacer()
                        Button("Undo") {
                            undoTake()
                        }
                        .buttonStyle(.bordered)
                        .appFont(weight: .semibold)
                        .foregroundColor(.red)
                    }
                }
                .padding(.top, 4)
            // Default action buttons
            } else {
                HStack {
                    Button{
                        takeMedication()
                    } label: {
                        Text("Take")
                            .appFont(weight: .semibold)
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.accentColor)
                    .tint(.green)
                    Spacer()
                    Button {
                        showDeleteAlert = true
                    } label: {
                        Text("Delete")
                            .appFont(weight: .semibold)
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.red)
                    .tint(.red)
                }
                .appFont(weight: .bold)
                .padding(.top, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity,alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(dynamicCardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    colorScheme == .dark
                    ? Color.white.opacity(0.15)
                    : Color.clear,
                    lineWidth: 1
                )
        )
        // Shift Alert
        .alert("Dose Taken \(shiftDescription)", isPresented: $showShiftAlert) {
            Button("Yes, Shift Schedule") {
                let id = activeMed.id
                let descriptor = FetchDescriptor<ActiveMedication>(
                    predicate: #Predicate { $0.id == id }
                )
                if let live = try? context.fetch(descriptor).first {
                    logAndAdvance(live: live)
                    shiftSchedule(by: shiftTime)
                }
            }
            Button("No, Keep Original", role: .cancel) {
                let id = activeMed.id
                let descriptor = FetchDescriptor<ActiveMedication>(
                    predicate: #Predicate { $0.id == id }
                )
                if let live = try? context.fetch(descriptor).first {
                    logAndAdvance(live: live)
                }
            }
        } message: {
            Text("You took this dose \(shiftDescription) than scheduled. Would you like to shift all your scheduled times to match?")
                .appFont()
        }
        // Delete confirmation
        .alert("Delete Medication", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteActiveMed()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \(activeMed.name) from your Active Medications? All Scheduled notifications will also be deleted.")
        }
    }
    
    // Dose taking Logic
    // Starts undo buffer and determines if schedule shift should be offered
    private func takeMedication() {
        let id = activeMed.id
        let descriptor = FetchDescriptor<ActiveMedication>(
            predicate: #Predicate { $0.id == id }
        )
        
        guard let live = try? context.fetch(descriptor).first else {
            print("Could not find live object")
            return
        }
        
        let now = Date()
        let scheduled = live.nextDose ?? now
        let leadTime = UserDefaults.standard.integer(forKey: "reminderLeadTime")
        let diffTime = Int(now.timeIntervalSince(scheduled) / 60)
        let adjustedDiff = diffTime + leadTime
        
        // If shifting is allowed and difference exceeds threshold, prepare shift alert
        if live.allowShift && abs(adjustedDiff) > shiftThreshold {
            shiftTime = diffTime
            previousNextDose = live.nextDose
        }
        
        pendingLive = live
        
        // Start undo animation
        undoProgress = 0.0
        showUndoBar = true
    
        undoTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            undoProgress += 0.1 / undoDuration
            if undoProgress >= 1.0 {
                commitTake()
            }
        }
    }
    
    // Commits dose after undo window closes
    private func commitTake() {
        undoTimer?.invalidate()
        undoTimer = nil
        showUndoBar = false
        undoProgress = 0.0
        
        guard let live = pendingLive else { return }
        pendingLive = nil
        
        if live.allowShift && abs(shiftTime) > shiftThreshold {
            showShiftAlert = true
        } else {
            logAndAdvance(live: live)
        }
    }
    
    // Cancels undo buffer
    private func undoTake() {
        // cancel the timer and reset
        undoTimer?.invalidate()
        undoTimer = nil
        showUndoBar = false
        undoProgress = 0.0
        pendingLive = nil
        shiftTime = 0
        previousNextDose = nil
        print("Take undone")
    }
    
    // Creates readable shift description using hours + minutes
    private var shiftDescription: String {
        let absMinutes = abs(shiftTime)
        let direction = shiftTime > 0 ? "late" : "early"
        if absMinutes >= 60 {
            let hours = absMinutes / 60
            let mins = absMinutes % 60
            if mins == 0 {
                return "\(hours)h \(direction)"
            }
            return "\(hours)h \(mins)m \(direction)"
        }
        return "\(absMinutes)m \(direction)"
    }
    
    // Logs the dose and computes the next scheduled dose
    private func logAndAdvance(live: ActiveMedication) {
        let scheduledTime = live.nextDose ?? Date()
        let takenTime = Date()
        let onTime = abs(takenTime.timeIntervalSince(scheduledTime)) <= 3600
        
        // Create log entry
        let log = MedicationLog (
            medicationName: live.name,
            scheduledTime: scheduledTime,
            takenTime: takenTime,
            wasTakenOnTime: onTime
        )
        context.insert(log)
        
        // Compute next dose based on schedule or intervalHours
        if !live.scheduleDays.isEmpty && !live.scheduleTimes.isEmpty {
            live.nextDose = computeNextDose(
                from: live.nextDose ?? Date(),
                scheduleDays: live.scheduleDays,
                scheduleTimes: live.scheduleTimes,
                skipping: live.nextDose
            )
        } else {
            live.nextDose = Date().addingTimeInterval(Double(live.intervalHours) * 3600)
        }
        
        // Save and reschedule notifications
        do {
            try context.save()
            print("Next dose: \(live.nextDose?.formatted(date: .abbreviated, time: .shortened) ?? "nil")")
            NotificationManager.scheduleNotification(for: live)
        } catch {
            print("Save Failed: \(error)")
        }
    }
    
    // Shifts all scheduleTimes by minutes
    private func shiftSchedule(by minutes: Int) {
        let id = activeMed.id
        let descriptor = FetchDescriptor<ActiveMedication>(
            predicate: #Predicate { $0.id == id }
        )
        
        guard let live = try? context.fetch(descriptor).first else { return }
        
        live.scheduleTimes = live.scheduleTimes.map { time in
            time.addingTimeInterval(Double(minutes) * 60)
        }
        
        let base = previousNextDose ?? Date()
        live.nextDose = computeNextDose(
            from: base,
            scheduleDays: live.scheduleDays,
            scheduleTimes: live.scheduleTimes,
            skipping: base
        )
        
        do {
            try context.save()
            print("Schedule shifted by \(minutes) minutes")
            NotificationManager.scheduleNotification(for: live) //reschedule notifications to match match new shifted times
        } catch {
            print("Shift save failed: \(error)")
        }
    }
    
    // Deletes active medication and cancels notifications
    private func deleteActiveMed() {
        let id = activeMed.id
        let descriptor = FetchDescriptor<ActiveMedication>(
            predicate: #Predicate {$0.id == id}
        )
        if let live = try? context.fetch(descriptor).first {
            NotificationManager.cancelNotification(for: activeMed)
            context.delete(live)
        }
    }
}

#Preview("PopulatedView") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ActiveMedication.self, MedicationLog.self, configurations: config)
    
    let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysToSunday = weekday - 1
        let sunday = calendar.date(byAdding: .day, value: -daysToSunday, to: today)!
    
    let sampleLogs: [(dayOffset: Int, medName: String, dosage: String, taken: Int, missed: Int)] = [
            (0, "Tylenol", "500–1000 mg", 2, 0),   // Sunday — perfect
            (1, "Advil",   "200–400 mg",  1, 1),   // Monday — one missed
            (2, "Tylenol", "500–1000 mg", 2, 0),   // Tuesday — perfect
            (3, "Claritin","10 mg",       0, 1),   // Wednesday — missed
            (4, "Tylenol", "500–1000 mg", 1, 1),   // Thursday — one missed
            (5, "Advil",   "200–400 mg",  1, 0),   // Friday — perfect
            (6, "Tylenol", "500–1000 mg", 2, 0),   // Saturday — perfect
        ]
        
        for entry in sampleLogs {
            guard let day = calendar.date(byAdding: .day, value: entry.dayOffset, to: sunday) else { continue }
            let scheduledTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
            
            // on time logs
            for _ in 0..<entry.taken {
                let log = MedicationLog(
                    medicationName: entry.medName,
                    scheduledTime: scheduledTime,
                    takenTime: scheduledTime.addingTimeInterval(300),
                    wasTakenOnTime: true
                )
                container.mainContext.insert(log)
            }
            
            // missed/late logs
            for _ in 0..<entry.missed {
                let log = MedicationLog(
                    medicationName: entry.medName,
                    scheduledTime: scheduledTime,
                    takenTime: scheduledTime.addingTimeInterval(7200),
                    wasTakenOnTime: false
                )
                container.mainContext.insert(log)
            }
        }
        
        let overdue = ActiveMedication(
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
            nextDose: Date().addingTimeInterval(-3600)
        )
        
        let dueSoon = ActiveMedication(
            name: "Advil",
            ingredient: ["Ibuprofen"],
            type: ["Pain", "Fever"],
            dosage: "200–400 mg",
            intervalHours: 6,
            maxDose: 4,
            maxUnit: 1200,
            med_description: "Used for pain, inflammation, and fever.",
            scheduleDays: [1, 2, 3, 4, 5],
            scheduleTimes: [
                Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
            ],
            nextDose: Date().addingTimeInterval(1800)
        )
        
        let later = ActiveMedication(
            name: "Claritin",
            ingredient: ["Loratadine"],
            type: ["Allergy"],
            dosage: "10 mg",
            intervalHours: 24,
            med_description: "Antihistamine for allergy symptoms.",
            nextDose: Date().addingTimeInterval(7200)
        )
        
        container.mainContext.insert(overdue)
        container.mainContext.insert(dueSoon)
        container.mainContext.insert(later)
        
        return Dashboard()
            .modelContainer(container)
            .environmentObject(FontManager())
}

#Preview("No Medications") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ActiveMedication.self, MedicationLog.self, configurations: config)
    
    let later = ActiveMedication(
        name: "Claritin",
        ingredient: ["Loratadine"],
        type: ["Allergy"],
        dosage: "10 mg",
        intervalHours: 24,
        med_description: "Antihistamine for allergy symptoms.",
        nextDose: Date().addingTimeInterval(7200)
    )
    
    container.mainContext.insert(later)
    
    return Dashboard()
        .modelContainer(container)
        .environmentObject(FontManager())
}
