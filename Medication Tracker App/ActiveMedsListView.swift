//
//  ActiveMedsListView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/30/26.
//

import Foundation
import SwiftUI
import SwiftData

struct ActiveMedsListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
        
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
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

struct ActiveMedCard: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var activeMed: ActiveMedication
    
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
    
    var cardColor: Color {
        guard let next = activeMed.nextDose else { return .blue }
        let now = Date()
        if next < now {
            return .red
        } else if next <= now.addingTimeInterval(3600) {
            return .yellow
        } else {
            return .blue
        }
    }
    
    private var dynamicCardBackground: Color {
        if colorScheme == .dark {
            return Color(.secondarySystemBackground)
        } else {
            return cardColor.opacity(0.20)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(activeMed.name)
                .appFont(weight: .bold)
            
//            if !activeMed.ingredient.isEmpty {
//                Text(activeMed.ingredient.joined(separator: ", "))
//                    .appFont()
//                    .foregroundColor(.secondary)
//                    .font(.caption)
//            }
            
//            if !activeMed.type.isEmpty {
//                HStack {
//                    ForEach(activeMed.type, id: \.self) { type in
//                        Text(type)
//                            .appFont()
//                            .font(.caption)
//                            .foregroundColor(Color.blue.opacity(1.15))
//                            .padding(.horizontal, 8)
//                            .padding(.vertical, 3)
//                            .cornerRadius(6)
//                    }
//                }
//            }
            
//            Text(activeMed.dosage)
//                .appFont()
//                .foregroundColor(.secondary)
            
            if !activeMed.scheduleDays.isEmpty {
                Text(frequencyLabel(for: activeMed.scheduleDays))
                    .appFont()
                    .foregroundColor(.secondary)
                    .font(.caption)
            }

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
            } else {
                    HStack {
                        Button {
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(dynamicCardBackground)
            )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(colorScheme == .dark ? 0.15 : 0), lineWidth: 1)
        )
        .overlay(alignment: .topTrailing) {
            Button {
                showEditSchedule = true
            } label: {
                Image(systemName: "pencil.circle.fill")
                    .font(.title)
                    .padding(8)
            }
        }
        .sheet(isPresented: $showEditSchedule) {
            EditScheduleSheet(activeMed: activeMed)
                .environmentObject(fontManager)
        }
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
        .alert("Delete Medication", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteActiveMed()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \(activeMed.name) from your Active Medications? All Scheduled notifications will also be deleted.")
        }
    }
    
    // Undo Buffer Idea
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
        
        if live.allowShift && abs(adjustedDiff) > shiftThreshold {
            shiftTime = diffTime
            previousNextDose = live.nextDose
        }
        
        pendingLive = live
        
        undoProgress = 0.0
        showUndoBar = true
    
        undoTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            undoProgress += 0.1 / undoDuration
            if undoProgress >= 1.0 {
                commitTake()
            }
        }
    }
    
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
    
    private func logAndAdvance(live: ActiveMedication) {
        let scheduledTime = live.nextDose ?? Date()
        let takenTime = Date()
        let onTime = abs(takenTime.timeIntervalSince(scheduledTime)) <= 3600
        
        let log = MedicationLog (
            medicationName: live.name,
            scheduledTime: scheduledTime,
            takenTime: takenTime,
            wasTakenOnTime: onTime
        )
        context.insert(log)
        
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
        
        do {
            try context.save()
            print("Next dose: \(live.nextDose?.formatted(date: .abbreviated, time: .shortened) ?? "nil")")
            NotificationManager.scheduleNotification(for: live)
        } catch {
            print("Save Failed: \(error)")
        }
    }
    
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
