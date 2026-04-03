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
    
    // SwiftData query for user-created medications
    @Query private var userMeds: [UserMedication]
    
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
                                
                                Button("Add") {
                                    addUserMedToActive(med)
                                }
                                .buttonStyle(.bordered)
                                .appFont(weight: .semibold)
                            }
                        }
                        .onDelete(perform: deleteUserMeds)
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

                                Button("Add") {
                                    addStaticMedToActive(med)
                                }
                                .buttonStyle(.bordered)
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
