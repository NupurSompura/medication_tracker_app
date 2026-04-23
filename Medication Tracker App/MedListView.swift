//
//  MedListView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI
import SwiftData

struct MedListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    // for search bar
    @State private var searchText = ""
    @State private var staticMeds: [StaticMedication] = []
    
    // feedback for button pressing (ex. Add, Delete, Remove)
    @State private var toastMessage: String = ""
    @State private var isToastVisible: Bool = false
    
    // confirmation for Delete and Remove
    @State private var medToRemove: String? = nil
    @State private var showRemoveAlert: Bool = false
    @State private var userMedToDelete: UserMedication? = nil
    @State private var showDeleteAlert: Bool = false
    
    // for adding a medication to Active Meds and Scheduling
    @State private var showScheduleSheet: Bool = false
    @State private var pendingStaticMed: StaticMedication? = nil
    @State private var pendingUserMed: UserMedication? = nil
    @State private var ScheduleDate: Date = Date()
    
    // SwiftData query for user-created and active medications
    @Query private var userMeds: [UserMedication]
    @Query private var activeMeds: [ActiveMedication]
    
    @State private var showCreateMedSheet: Bool = false
    
    // filters the hard-coded medications
    // search for static list
    var filteredStaticMeds: [StaticMedication] {
        guard !searchText.isEmpty else {return staticMeds}
        return staticMeds.filter { $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.ingredient.contains { $0.localizedCaseInsensitiveContains(searchText)} ||
            $0.type.contains { $0.localizedCaseInsensitiveContains(searchText)}
        }
    }
    
    // filters the user-created medications
    // search for dynamic list
    var filteredUserMeds: [UserMedication] {
        guard !searchText.isEmpty else {return userMeds}
        return userMeds.filter { $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.ingredient.contains { $0.localizedCaseInsensitiveContains(searchText)} ||
            $0.type.contains { $0.localizedCaseInsensitiveContains(searchText)}
        }
    }
    
    private func isActive (_ name: String) -> Bool {
        activeMeds.contains { $0.name == name }
    }
    
    var body: some View {
        NavigationView{
            ZStack {
                VStack {
                    // Search Bar
                    TextField("Search medications by name, ingredients, or type", text: $searchText)
                        .appFont()
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .padding(.top)
                    List {
                        // list of user created medications
                        Section() {
                            if userMeds.isEmpty {
                                Button {
                                    showCreateMedSheet = true
                                } label: {
                                    HStack {
                                        Spacer()
                                        Text("Create Medication")
                                            .appFont(weight: .semibold)
                                        Spacer()
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.accentColor)
                                .padding(.vertical, 8)
                            } else { ForEach(filteredUserMeds) { med in
                                UserMedRow(
                                    med: med,
                                    isActive: isActive(med.name),
                                    onAdd: {
                                        pendingUserMed = med
                                        ScheduleDate = Date()
                                        showScheduleSheet = true
                                    },
                                    onRemove: {
                                        medToRemove = med.name
                                        showRemoveAlert = true
                                    }
                                )
                            }
                            .onDelete { offsets in
                                if let index = offsets.first {
                                    userMedToDelete = userMeds[index]
                                    showDeleteAlert = true
                                }
                            }
                        }
                        } header: {
                            
                            if !userMeds.isEmpty {
                                Text("Your Medications")
                                    .appFont(weight: .semibold)
                            }
                        }
                        
                        // list of hard-coded medications
                        Section("Medications") {
                            ForEach(filteredStaticMeds) { med in
                                StaticMedRow(
                                    med: med,
                                    isActive: isActive(med.name),
                                    onAdd: {
                                        pendingStaticMed = med
                                        ScheduleDate = Date()
                                        showScheduleSheet = true
                                    },
                                    onRemove: {
                                        medToRemove = med.name
                                        showRemoveAlert = true
                                    }
                                )
                            }
                        }
                    }
                    .onAppear {
                        if staticMeds.isEmpty {
                            staticMeds = loadMedications()
                            print("Loaded static meds: ", staticMeds.count)
                        }
                    }
                    .refreshable {
                        staticMeds = loadMedications()
                    }
                }
                
                if isToastVisible {
                    VStack {
                        Spacer()
                        Text(toastMessage)
                            .appFont(weight: .semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.black.opacity(0.75))
                            .cornerRadius(20)
                            .padding(.bottom, 32)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle("Medications")
            .appFont(weight: .semibold)
            // Plus button for adding new user-created medications
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateMedSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCreateMedSheet) {
                CreateMedView()
                    .environmentObject(fontManager)
            }
            .alert("Remove Medication", isPresented: $showRemoveAlert) {
                Button("Remove", role: .destructive) {
                    if let name = medToRemove {
                        removeFromActive(name: name)
                        showToastMessage("Removed \(name)")
                        medToRemove = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    medToRemove = nil
                }
            } message: {
                let medName = medToRemove ?? "this medication"
                Text("Are you sure you want to remove \(medName) from your Active Medications? All Scheduled notifications will also be deleted.")
            }
            .alert("Delete Medication", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let med = userMedToDelete {
                        context.delete(med)
                        showToastMessage("Deleted \(med.name)")
                        userMedToDelete = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    userMedToDelete = nil
                }
            } message: {
                Text("Are you sure you want to delete \(userMedToDelete?.name ?? "this medication")? It will be permanently deleted.")
            }
            .sheet(isPresented: $showScheduleSheet) {
                ScheduleSheet (
                    medName: pendingStaticMed?.name ?? pendingUserMed?.name ?? "Medication",
                    intervalHours: pendingStaticMed?.intervalHours ?? pendingUserMed?.intervalHours ?? 4,
                    maxDose: pendingStaticMed?.maxDose ?? pendingUserMed?.maxDose ?? 0,
                    ScheduleDate: $ScheduleDate,
                    onConfirm: {days, times, hasLimit, allowShift in
                        confirmSchedule(days: days, times: times, hasLimit: hasLimit, allowShift: allowShift)},
                    onCancel: cancelSchedule
                )
            }
        }
    }
    
    private func confirmSchedule(days: [Int], times: [Date], hasLimit: Bool, allowShift: Bool) {
        if let med = pendingStaticMed {
            addStaticMedToActive(med, scheduleDays: days, scheduleTimes: times, hasLimit: hasLimit, allowShift: allowShift)
            showToastMessage("Added \(med.name)")
            pendingStaticMed = nil
        } else if let med = pendingUserMed {
            addUserMedToActive(med, scheduleDays: days, scheduleTimes: times, hasLimit: hasLimit, allowShift: allowShift)
            showToastMessage("Added \(med.name)")
            pendingUserMed = nil
        }
        showScheduleSheet = false
    }
    
    private func cancelSchedule() {
        pendingStaticMed = nil
        pendingUserMed = nil
        showScheduleSheet = false
    }
    
    private func showToastMessage (_ message: String) {
        toastMessage = message
        withAnimation {
            isToastVisible = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                isToastVisible = false
            }
        }
    }
    
    private func removeFromActive (name: String) {
        if let med = activeMeds.first(where: { $0.name == name }) {
            NotificationManager.cancelNotification(for: med)
            context.delete(med)
        }
    }
    
    // function for deleting user medications from the Medication List
    private func deleteUserMeds(at offsets: IndexSet) {
        for index in offsets {
            context.delete(userMeds[index])
        }
    }
    
    private func addUserMedToActive(_ med: UserMedication, scheduleDays: [Int], scheduleTimes: [Date], hasLimit: Bool, allowShift: Bool) {
        let nextDose = computeNextDose(from: Date(), scheduleDays: scheduleDays, scheduleTimes: scheduleTimes)
        let active = ActiveMedication(
            name: med.name,
            ingredient: med.ingredient,
            type: med.type,
            dosage: med.dosage,
            intervalHours: med.intervalHours,
            maxDose: med.maxDose,
            maxUnit: med.maxUnit,
            med_description: med.med_description,
            scheduleDays: scheduleDays,
            scheduleTimes: scheduleTimes,
            hasLimit: hasLimit,
            allowShift: allowShift,
            nextDose: nextDose
            
        )
        context.insert(active)
        NotificationManager.scheduleNotification(for: active) // SWITCH TO FALSE IF NOT TESTING
    }
    
    private func addStaticMedToActive(_ med: StaticMedication, scheduleDays: [Int], scheduleTimes: [Date], hasLimit: Bool, allowShift: Bool) {
        let nextDose = computeNextDose(from: Date(), scheduleDays: scheduleDays, scheduleTimes: scheduleTimes)
        let newMed = ActiveMedication(
            name: med.name,
            ingredient: med.ingredient,
            type: med.type,
            dosage: med.dosage,
            intervalHours: med.intervalHours,
            maxDose: med.maxDose,
            maxUnit: med.maxUnit,
            med_description: med.med_description,
            scheduleDays: scheduleDays,
            scheduleTimes: scheduleTimes,
            hasLimit: hasLimit,
            allowShift: allowShift,
            nextDose: nextDose
            
        )
        context.insert(newMed)
        NotificationManager.scheduleNotification(for: newMed) // SWITCH TO FALSE IF NOT TESTING
    }
}

struct UserMedRow: View {
    let med: UserMedication
    let isActive: Bool
    let onAdd: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            NavigationLink(destination: MedDetailView(userMedication: med)) {
                Text(med.name)
                    .appFont()
                    .foregroundColor(.accentColor)
            }
            Spacer()
            Button {
                if isActive { onRemove() } else { onAdd() }
            } label: {
                if isActive {
                    Image(systemName: "calendar.badge.minus")
                        .foregroundColor(.red)
                        .font(.title3)
                } else {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(.accentColor)
                        .font(.title3)
                }
            }
            .buttonStyle(.bordered)
            .foregroundColor(isActive ? .red : .primary)
            .appFont(weight: .semibold)
        }
    }
}

struct StaticMedRow: View {
    let med: StaticMedication
    let isActive: Bool
    let onAdd: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            NavigationLink(destination: MedDetailView(staticMedication: med)) {
                Text(med.name)
                    .appFont()
                    .foregroundColor(.accentColor)
            }
            Spacer()
            Button {
                if isActive { onRemove() } else { onAdd() }
            }label: {
                if isActive {
                    Image(systemName: "calendar.badge.minus")
                        .foregroundColor(.red)
                        .font(.title3)
                } else {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(.accentColor)
                        .font(.title3)
                }
            }
            .buttonStyle(.bordered)
            .foregroundColor(isActive ? .red : .primary)
            .appFont(weight: .semibold)
        }
    }
}


#Preview("Only Static Meds") {
    MedListView()
        .environmentObject(FontManager())
    
}

#Preview("User Med for Edit") {
    let view: some View = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: UserMedication.self, configurations: config)
        
        // Insert a sample medication so EditMedView has something to edit
        let sampleMed = UserMedication(
            name: "Ibuprofen",
            ingredient: ["Ibuprofen"],
            type: ["NSAID"],
            dosage: "200mg",
            intervalHours: 6,
            maxDose: 6,
            maxUnit: 1200,
            med_description: "Pain reliever",
            nextDose: Date()
        )
        let sampleMed1 = UserMedication(
            name: "Ibuprofen",
            ingredient: ["Ibuprofen"],
            type: ["NSAID"],
            dosage: "200mg",
            intervalHours: 6,
            maxDose: 6,
            maxUnit: 1200,
            med_description: "Pain reliever",
            nextDose: Date()
        )
        let sampleMed2 = UserMedication(
            name: "Ibuprofen",
            ingredient: ["Ibuprofen"],
            type: ["NSAID"],
            dosage: "200mg",
            intervalHours: 6,
            maxDose: 6,
            maxUnit: 1200,
            med_description: "Pain reliever",
            nextDose: Date()
        )
        
        container.mainContext.insert(sampleMed)
        container.mainContext.insert(sampleMed1)
        container.mainContext.insert(sampleMed2)

        
        return MedListView()
            .modelContainer(container)
            .environmentObject(FontManager())
    }()
    view
}

