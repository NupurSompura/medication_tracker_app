//
//  MedListView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct MedListView: View {
    let medications = loadMedications()
    
    init() {
        print("Loaded medications:", medications) // debug: to print meds in console
    }
    
    var body: some View {
        NavigationView{
            List(medications) { med in
                NavigationLink(destination: MedDetailView(medication: med)) {
                    Text(med.name)
                }
            }
            .navigationBarTitle("Medications")
            .navigationTitle("Medications")
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                NavigationLink(destination: CreateMedView()) {
                                    Image(systemName: "plus")
                                }
                            }
                        }
        }
    }
}

#Preview {
    MedListView()
}
