//
//  CreateMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/23/26.
//

import SwiftUI
import SwiftData

struct CreateMedView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
        
    @State private var name = ""
    @State private var dosage = ""
    @State private var intervalHours = 8
    @State private var description = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Medication Details").appFont(weight: .semibold)) {
                    TextField("Name", text: $name).appFont()
                    
                    TextField("Dosage (e.g. 200mg)", text: $dosage).appFont()
                    
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24).appFont()
                    
                    TextField("Description (optional)", text: $description).appFont()
                }
            }
            .navigationTitle("Create New Medication")
            .appFont(weight: .semibold)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newMed = UserMedication(
                            name: name,
                            dosage: dosage,
                            intervalHours: intervalHours,
                            med_description: description,
                            nextDose: nil,
                        )
                        context.insert(newMed)
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                    .appFont(weight: .bold)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .appFont()
                }
            }
        }
    }
}

#Preview {
    CreateMedView()
        .environmentObject(FontManager())
}
