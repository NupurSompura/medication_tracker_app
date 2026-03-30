//
//  MedListView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct MedListView: View {
    @EnvironmentObject var medStorage: MedStorage
    @EnvironmentObject var fontManager: FontManager
    
    @State private var searchText = ""
    
    // hard-cdoed medications in a static JSON
    // can't be changed of deleted
    let medications = loadMedications()
    
    init() {
        print("Loaded medications:", medications) // debug: to print meds in console
    }
    
    // filters the hard-coded medications
    // search for static list
    var filteredStaticMeds: [Medication] {
        if searchText.isEmpty {
            return medications
        } else {
            return medications.filter { med in
                med.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    // filters the user-created medications
    // search for dynamic list
    var filteredUserMeds: [Medication] {
        searchText.isEmpty
            ? medStorage.userMeds
        : medStorage.userMeds.filter { $0.name.localizedCaseInsensitiveContains(searchText)}
    }
    
    var body: some View {
        NavigationView{
            VStack {
                // Search Bar
                TextField("Search medications", text: $searchText)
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
                            NavigationLink(destination: MedDetailView(medication: med)) {
                                Text(med.name)
                                    .appFont()
                                    .foregroundColor(.blue)
                            }
                        }
                        // user-meds can be deleted
                        .onDelete {offset in
                            medStorage.delete(at: offset)
                        }
                    }
                    
                    // list of hard-coded medications
                    Section("Medications") {
                        ForEach(filteredStaticMeds) { med in
                                NavigationLink(destination: MedDetailView(medication: med)) {
                                Text(med.name)
                                    .appFont()
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Medications")
            .appFont(weight: .semibold)
            // Plus button for adding new user-created medications
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(
                        destination: CreateMedView { newMed in
                            medStorage.add(newMed)
                        }
                    ) { Image(systemName: "plus") }
                }
            }
        }
    }
}

#Preview {
    MedListView()
        .environmentObject(MedStorage())
        .environmentObject(FontManager())
}
