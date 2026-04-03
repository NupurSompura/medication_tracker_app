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
    
    @State private var searchText = ""
    @State private var staticMeds: [StaticMedication] = []
    
    @State private var toastMessage: String = ""
    @State private var isToastVisible: Bool = false
    
    @State private var medToRemove: String? = nil
    @State private var showRemoveAlert: Bool = false
    @State private var userMedToDelete: UserMedication? = nil
    @State private var showDeleteAlert: Bool = false
    
    // SwiftData query for user-created and active medications
    @Query private var userMeds: [UserMedication]
    @Query private var activeMeds: [ActiveMedication]
    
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
                        Section("Your Medications") {
                            ForEach(filteredUserMeds) { med in
                                HStack {
                                    NavigationLink(destination: MedDetailView(userMedication: med)) {
                                        Text(med.name)
                                            .appFont()
                                            .foregroundColor(.blue)
                                    }
                                    Spacer()
                                    
                                    let isActive = activeMeds.contains { $0.name == med.name }
                                    
                                    Button(isActive ? "Remove" : "Add") {
                                        if isActive {
                                            medToRemove = med.name
                                            showRemoveAlert = true
                                        } else {
                                            addUserMedToActive(med)
                                            showToastMessage("Added \(med.name)")
                                            
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .foregroundColor(isActive ? .red : .primary)
                                    .appFont(weight: .semibold)
                                }
                            }
                            .onDelete { offsets in
                                if let index = offsets.first {
                                    userMedToDelete = userMeds[index]
                                    showDeleteAlert = true
                                }
                            }
                        }
                        
                        // list of hard-coded medications
                        Section("Medications") {
                            ForEach(filteredStaticMeds) { med in
                                HStack {
                                    NavigationLink {
                                        MedDetailView(staticMedication: med)
                                    } label: {
                                        Text(med.name)
                                            .appFont()
                                            .foregroundColor(.blue)
                                    }
                                    
                                    Spacer()
                                    
                                    let isActive = activeMeds.contains { $0.name == med.name }
                                    Button(isActive ? "Remove" : "Add") {
                                        if isActive {
                                            medToRemove = med.name
                                            showRemoveAlert = true
                                        } else {
                                            addStaticMedToActive(med)
                                            showToastMessage("Added \(med.name)")
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .foregroundColor(isActive ? .red : .primary)
                                    .appFont(weight: .semibold)
                                }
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
                    NavigationLink(
                        destination: CreateMedView())
                            { Image(systemName: "plus") }
                }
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
                Text("Are you sure you ant to remove \(medToRemove ?? "this medication") from your Active Medications?")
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
        }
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
            context.delete(med)
        }
    }
    
    // function for deleting user medications from the Medication List
    private func deleteUserMeds(at offsets: IndexSet) {
        for index in offsets {
            context.delete(userMeds[index])
        }
    }
    
    private func addUserMedToActive(_ med: UserMedication) {
        let active = ActiveMedication(
            name: med.name,
            ingredient: med.ingredient,
            type: med.type,
            dosage: med.dosage,
            intervalHours: med.intervalHours,
            med_description: med.med_description,
            nextDose: Date().addingTimeInterval(Double(med.intervalHours) * 3600)
        )
        context.insert(active)
    }
    
    private func addStaticMedToActive(_ med: StaticMedication) {
        let newMed = ActiveMedication(
            name: med.name,
            ingredient: med.ingredient,
            type: med.type,
            dosage: med.dosage,
            intervalHours: med.intervalHours,
            med_description: med.med_description,
            nextDose: Date().addingTimeInterval(Double(med.intervalHours) * 3600)
        )
        context.insert(newMed)
    }
}

#Preview {
    MedListView()
        .environmentObject(FontManager())
    
}
