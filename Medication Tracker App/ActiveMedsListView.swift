//
//  ActiveMedsListView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/30/26.
//

import Foundation
import SwiftUI
import SwiftData

// Displays all active medications sorted by nextDose
// Uses SwiftData @Query to automatically update when data changes
struct ActiveMedsListView: View {
    @Environment(\.modelContext) private var context // SwiftData
    @EnvironmentObject var fontManager: FontManager // Font Manager for global fonts
    
    // Fetch all ActiveMedication objects sorted by nextDose
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
        
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                // If no active medications, show empty state
                if activeMeds.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.largeTitle)
                        Text("No Active Medications Currently.")
                            .appFont()
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                // Otherwise show scrollable list of cards
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(activeMeds) { med in
                                NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                    ActiveMedCard(activeMed: med)
                                }
                                .buttonStyle(.plain)
                                .id(med.id.uuidString)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Active Medications")
            .padding(.horizontal)
            .appFont(weight: .semibold)
            // Add new medication button - top corner of View
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: MedListView()) {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

// A single medication card showing schedule, next dose, and actions.
struct ActiveMedCard: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var activeMed: ActiveMedication // Live SwiftData Binding
    
    // Shift Tracker
    @State private var showShiftAlert: Bool = false
    @State private var showDeleteAlert: Bool = false
    @State private var shiftTime: Int = 0
    @State private var previousNextDose: Date? = nil
    
    @AppStorage("shiftThreshold") private var shiftThreshold: Int = 30
    
    // Undo Buffer
    @State private var showUndoBar: Bool = false
    @State private var undoProgress: Double = 0.0
    @State private var undoTimer: Timer? = nil
    @State private var pendingLive: ActiveMedication? = nil
    let undoDuration: Double = 2.0
    
    @State private var showEditSchedule: Bool = false
    
    // Card color based on nextDose timing
    var cardColor: Color {
        guard let next = activeMed.nextDose else { return .blue }
        let now = Date()
        if next < now {
            return .red // Overdue
        } else if next <= now.addingTimeInterval(3600) {
            return .yellow // Due soon
        } else {
            return .blue // Due later than an hour
        }
    }
    
    // Background adapts to light/dark mode
    private var dynamicCardBackground: Color {
        if colorScheme == .dark {
            return Color(.secondarySystemBackground)
        } else {
            return cardColor.opacity(0.20)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Medication name
            Text(activeMed.name)
                .appFont(weight: .bold)
            
            // Schedule days (e.g., "Sun–Sat")
            if !activeMed.scheduleDays.isEmpty {
                Text(frequencyLabel(for: activeMed.scheduleDays))
                    .appFont()
                    .foregroundColor(.secondary)
                    .font(.caption)
            }

            // Schedule times w/ horizontal scroll
            if !activeMed.scheduleTimes.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(activeMed.scheduleTimes.sorted(), id: \.self) { time in
                            Text(time.formatted(date: .omitted, time: .shortened))
                                .appFont()
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(cardColor.opacity(0.50))
                                .cornerRadius(6)
                        }
                    }
                }
            }
            
            // Next dose indicator
            if let next = activeMed.nextDose {
                let now = Date()
                let calendar = Calendar.current
                let isToday = calendar.isDateInToday(next)
                
                if next < now {
                    Text("Overdue since \(next.formatted(date: .abbreviated, time: .shortened))")
                        .appFont(weight: .light)
                        .padding(4)
                        .border(Color.red, width: 2)
                        .cornerRadius(4)
                } else if isToday {
                    // same day — just show time
                    Text("Due at \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont(weight: .light)
                        .padding(6)
                        .border(Color.yellow, width: 2)
                        .cornerRadius(4)

                } else {
                    Text("Due \(next.formatted(date: .abbreviated, time: .shortened))")
                        .appFont(weight: .light)
                        .padding(6)
                        .border(Color.blue, width: 2)
                        .cornerRadius(4)
                }
            }

            // Undo bar shown after tapping "Take"
            if showUndoBar {
                VStack(spacing: 6) {
                    // progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.systemGray5))
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(cardColor)
                                .frame(width: geo.size.width * undoProgress, height: 6)
                                .animation(.linear(duration: 0.1), value: undoProgress)
                        }
                    }
                    .frame(height: 6)
                    
                    // Undo Button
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
            // Normal action buttons
            } else {
                    HStack {
                        Button {
                            takeMedication() // starts undo buffer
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(dynamicCardBackground)
            )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(colorScheme == .dark ? 0.15 : 0), lineWidth: 1)
        )
        // Edit schedule button
        .overlay(alignment: .topTrailing) {
            Button {
                showEditSchedule = true
            } label: {
                Image(systemName: "pencil.circle.fill")
                    .font(.title)
                    .padding(8)
            }
        }
        // Edit schedule sheet
        .sheet(isPresented: $showEditSchedule) {
            EditScheduleSheet(activeMed: activeMed)
                .environmentObject(fontManager)
        }
        // Shift alert Ex. You took this dose later than scheduled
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
        // Delete confirmation for active med
        .alert("Delete Medication", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteActiveMed()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \(activeMed.name) from your Active Medications? All Scheduled notifications will also be deleted.")
        }
    }
    
    // Taking Medication Logic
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
    
    // Finalizes dose after undo window closes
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
    
    // Readable shift description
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
        
        // Compute next dose based on schedule or intervalHours if not found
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
            NotificationManager.scheduleNotification(for: live) // cancel old notif and reschedule
        } catch {
            print("Shift save failed: \(error)")
        }
    }
    
    // Deletes the medication and cancels notifications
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

#Preview("Filled") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ActiveMedication.self, MedicationLog.self, configurations: config)
        
        let sample1 = ActiveMedication(
            name: "Tylenol",
            ingredient: ["Acetaminophen"],
            type: ["Pain", "Fever"],
            dosage: "500–1000 mg",
            intervalHours: 4,
            maxDose: 4,
            maxUnit: 1200,
            med_description: "Used for pain and fever relief.",
            scheduleDays: [1, 2, 3, 4, 5],
            scheduleTimes: [
            Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
            ],
            nextDose: Date().addingTimeInterval(3600)
        )
        
        let sample3 = ActiveMedication(
            name: "Benadryl",
            ingredient: ["Diphenhydramine"],
            type: ["Allergy", "Sleep"],
            dosage: "25–50 mg",
            intervalHours: 6,
            med_description: "Used for allergies and sometimes as a sleep aid.",
            scheduleDays: [0, 1, 2, 3, 4, 5, 6],
            scheduleTimes: [
            Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!,
            Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!
            ],
            nextDose: Date().addingTimeInterval(+100000)
        )
        
        let sample4 = ActiveMedication(
            name: "Aleve",
            ingredient: ["Naproxen"],
            type: ["Pain"],
            dosage: "220 mg",
            intervalHours: 8,
            med_description: "Long-lasting pain reliever.",
            scheduleDays: [1, 2, 3, 4, 5],
            scheduleTimes: [
            Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
            ],
            nextDose: Date().addingTimeInterval(-3600)
            // 1 hour ago = overdue
        )
    
    container.mainContext.insert(sample1)
    container.mainContext.insert(sample3)
    container.mainContext.insert(sample4)
    
    return ActiveMedsListView()
        .modelContainer(container)
        .environmentObject(FontManager())
}

#Preview("Empty") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ActiveMedication.self, MedicationLog.self, configurations: config)
    
    return ActiveMedsListView()
        .modelContainer(container)
        .environmentObject(FontManager())
}
