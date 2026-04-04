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
    
    // separated int and unit of dosage
    @State private var dosageAmount: Int = 0
    @State private var dosageUnit: String = "mg"
    let unitOptions: [String] = ["mg", "mL", "g", "tablet(s)", "capsule(s)", "drop(s)"]
    
    @State private var ingredientInput = ""
    @State private var ingredients: [String] = []
    
    @State private var selectedTypes: Set<String> = []
    @State private var otherTypes: [String] = []
    @State private var otherTypeInput = ""
    
    @State private var intervalHours = 8
    @State private var description = ""
    
    @State private var maxDose: Int = 0
    @State private var maxUnit: Int = 0
    @State private var noLimit: Bool = false
    
    let typeOptions = ["Pain", "Fever", "Cold", "Flu", "Allergy", "Sleep", "Digestive", "Vitamin", "Other"]
    
    var finalTypes: [String] {
        var types = Array(selectedTypes).filter { $0 != "Other" }
        types.append(contentsOf: otherTypes)
        return types
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Medication Details").appFont(weight: .semibold)) {
                    TextField("Name", text: $name).appFont()
                    
                    HStack {
                        TextField("Amount", value: $dosageAmount, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .appFont()
                        Picker("Unit", selection: $dosageUnit) {
                            ForEach(unitOptions, id: \.self) { unit in
                                Text(unit).tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24).appFont()
                    
                    TextField("Description (optional)", text: $description).appFont()
                }
                
                Section(header: Text("Daily Limit")) {
                    Toggle("No Daily Limit", isOn: $noLimit)
                        .appFont()
                    
                    if !noLimit {
                            Button("Calculate Daily Limit") {
                                if dosageAmount > 0 && intervalHours > 0 {
                                    maxDose = 24 / intervalHours
                                    maxUnit = maxDose * dosageAmount
                                }
                            }
                            .appFont(weight: .semibold)
                            .buttonStyle(.borderedProminent)
                        Stepper("Max doses per day: \(maxDose)", value: $maxDose, in: 0...24)
                            .appFont()
                        Stepper("Max unit dose: \(maxUnit)", value: $maxUnit, in: 0...10000)
                            .appFont()
                    }
                }
                
                Section(header: Text("Active Ingredients").appFont(weight: .semibold)) {
                    HStack {
                        TextField("Add ingredients (e.g. Ibuprofen", text: $ingredientInput).appFont()
                        Button("Add") {
                            let trimmed = ingredientInput.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty && !ingredients.contains(trimmed) {
                                ingredients.append(trimmed)
                                ingredientInput = ""
                            }
                        }
                        .disabled(ingredientInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        .appFont(weight: .semibold)
                    }
                    
                    if !ingredients.isEmpty {
                        ForEach(ingredients, id: \.self) { ingredient in
                            HStack {
                                Text(ingredient).appFont()
                                Spacer()
                                Button {
                                    ingredients.removeAll { $0 == ingredient }
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                Section(header: Text("Type").appFont(weight: .semibold)) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                        ForEach(typeOptions, id: \.self) { option in
                            let isSelected = selectedTypes.contains(option)
                            Button {
                                if option == "Other" {
                                    if selectedTypes.contains("Other") {
                                        selectedTypes.remove("Other")
                                        otherTypes = []
                                        otherTypeInput = ""
                                    } else {
                                        selectedTypes.insert("Other")
                                    }
                                } else {
                                    if isSelected {
                                        selectedTypes.remove(option)
                                    } else {
                                        selectedTypes.insert(option)
                                    }
                                }
                            } label: {
                                Text(option)
                                    .appFont()
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
                                    .foregroundColor(isSelected ? .blue : .primary)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            
                        }
                    }
                    .padding(.vertical, 4)
                    if selectedTypes.contains("Other") {
                        HStack {
                            TextField("Enter Custom Type", text: $otherTypeInput)
                                .appFont()
                            Button("Add") {
                                let trimmed = otherTypeInput.trimmingCharacters(in: .whitespaces)
                                if !trimmed.isEmpty && !otherTypes.contains(trimmed){
                                    otherTypes.append(trimmed)
                                    otherTypeInput = ""
                                }
                            }
                            .disabled(otherTypeInput.trimmingCharacters(in: .whitespaces).isEmpty)
                            .appFont(weight: .semibold)
                        }
                        
                        ForEach(otherTypes, id: \.self) { custom in
                            HStack {
                                Text(custom).appFont()
                                Spacer()
                                Button {
                                    otherTypes.removeAll { $0 == custom }
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Create Medication")
            .appFont(weight: .semibold)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        print("Before Save")
                        let dosageString = "\(dosageAmount) \(dosageUnit)"
                        print("dosageString \(dosageString)")
                        
                        let newMed = UserMedication(
                            name: name,
                            ingredient: ingredients,
                            type: finalTypes,
                            dosage: dosageString,
                            intervalHours: intervalHours,
                            maxDose: noLimit ? 0 : maxDose,
                            maxUnit: noLimit ? 0 : maxUnit,
                            med_description: description,
                            nextDose: nil,
                        )
                        context.insert(newMed)
                        
                        do {
                            try context.save()
                            print("✅ Saved: \(newMed.name)")
                        } catch {
                            print("❌ Save failed: \(error)")
                        }
                            
                            dismiss()
                        
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosageAmount == 0)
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
