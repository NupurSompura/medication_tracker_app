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
    
    let medications = loadMedications()
    
    init() {
        print("Loaded medications:", medications) // debug: to print meds in console
    }
    
    var filteredMeds: [Medication] {
        if searchText.isEmpty {
            return medications
        } else {
            return medications.filter { med in
                med.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView{
            VStack {
                TextField("Search medications", text: $searchText)
                    .appFont()
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.top)
                List(filteredMeds) { med in
                    NavigationLink(destination: MedDetailView(medication: med)) {
                        Text(med.name)
                            .appFont()
                    }
                }
            }
            .navigationTitle("Medications")
            .appFont(weight: .semibold)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(
                        destination: CreateMedView { newMed in
                            medStorage.add(newMed)
                        }
                    ) {
                        Image(systemName: "plus")
                    }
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
