//
//  EditMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/4/26.
//

import SwiftUI
import SwiftData

// Screen for editing an existing UserMedication. All fields are pre‑populated
// from the medication being edited, and changes are saved back into SwiftData
struct EditMedView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var fontManager: FontManager
    
    @Bindable var medication: UserMedication
    
    // pre-populate fields from existing medication
    @State private var name: String
    @State private var dosageAmountText: String
    @State private var dosageUnit: String
    @State private var intervalHours: Int
    @State private var description: String
    @State private var ingredients: [String]
    @State private var ingredientInput: String = ""
    
    @State private var selectedTypes: Set<String>
    @State private var otherTypes: [String]
    @State private var otherTypeInput: String = ""
    
    // checks if daily limits applies
    @State private var hasLimit: Bool
    
    // Dose unit + tpye options
    let unitOptions: [String] = ["mg", "mL", "g", "pill(s)", "drop(s)", "unit(s)"]
    let typeOptions = ["Pain", "Fever", "Cold", "Flu", "Allergy", "Sleep", "Digestive", "Vitamin", "Other"]
    
    // Initializer - extracts values from the existing medication and populates @State fields.
    init(medication: UserMedication) {
        self.medication = medication
        
        // parse dosage string back into amount and unit
        let parts = medication.dosage.split(separator: " ", maxSplits: 1)
        let amount = parts.first.map(String.init) ?? ""
        let unit = parts.count > 1 ? String(parts[1]) : "mg"
        
        // pre-populate all fields
        _name = State(initialValue: medication.name)
        _dosageAmountText = State(initialValue: amount)
        _dosageUnit = State(initialValue: unit)
        _intervalHours = State(initialValue: medication.intervalHours)
        _description = State(initialValue: medication.med_description)
        _ingredients = State(initialValue: medication.ingredient)
        _hasLimit = State(initialValue: medication.maxDose > 0 && medication.maxUnit > 0)
        
        // separate known types from custom ones
        let knownTypes = ["Pain", "Fever", "Cold", "Flu", "Allergy", "Sleep", "Digestive", "Vitamin"]
        let existingTypes = Set(medication.type)
        let known = existingTypes.intersection(knownTypes)
        let custom = existingTypes.subtracting(knownTypes)
        
        // If custom types exist, include "Other" as selected
        _selectedTypes = State(initialValue: custom.isEmpty ? known : known.union(["Other"]))
        _otherTypes = State(initialValue: Array(custom))
    }
    
    // Computed variables
    var finalTypes: [String] {
        var types = Array(selectedTypes).filter { $0 != "Other" }
        types.append(contentsOf: otherTypes)
        return types
    }
    
    var dosageAmount: Int {
        Int(dosageAmountText) ?? 0
    }
    
    var calculatedMaxDose: Int {
        guard intervalHours > 0 else { return 0 }
        return 24 / intervalHours
    }
    
    var calculatedMaxUnit: Int {
        return calculatedMaxDose * dosageAmount
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Medication Detail Section
                Section(header: Text("Medication Details").appFont(weight: .semibold)) {
                    TextField("Name", text: $name)
                        .appFont()
                    
                    // Dosage amount + unit picker
                    HStack {
                        TextField("Amount", text: $dosageAmountText)
                            .keyboardType(.numberPad)
                            .appFont()
                        
                        Picker("Unit", selection: $dosageUnit) {
                            ForEach(unitOptions, id: \.self) { unit in
                                Text(unit).tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    // Intervals between doses
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24)
                        .appFont()
                    
                    // Optional Description
                    TextField("Description (optional)", text: $description)
                        .appFont()
                }
                
                // Active Ingredients Section
                Section(header: Text("Active Ingredients").appFont(weight: .semibold)) {
                    HStack {
                        TextField("Add ingredient (e.g. Ibuprofen)", text: $ingredientInput)
                            .appFont()
                        Button {
                            let trimmed = ingredientInput.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty && !ingredients.contains(trimmed) {
                                ingredients.append(trimmed)
                                ingredientInput = ""
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.accentColor)
                                .font(.title3)
                        }
                        .disabled(ingredientInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        .appFont(weight: .semibold)
                    }
                    
                    // List of added ingredients
                    ForEach(ingredients, id: \.self) { ingredient in
                        HStack {
                            Text(ingredient).appFont()
                            Spacer()
                            Button {
                                ingredients.removeAll { $0 == ingredient }
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                // Types - categorizing
                Section(header: Text("Type").appFont(weight: .semibold)) {
                    // Grid of type options
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 10) {
                        ForEach(typeOptions, id: \.self) { option in
                            let isSelected = selectedTypes.contains(option)
                            Button {
                                // Toggle custom type mode
                                if option == "Other" {
                                    if selectedTypes.contains("Other") {
                                        selectedTypes.remove("Other")
                                        otherTypes = []
                                        otherTypeInput = ""
                                    } else {
                                        selectedTypes.insert("Other")
                                    }
                                } else {
                                    // Toggle built-in type
                                    if isSelected {
                                        selectedTypes.remove(option)
                                    } else {
                                        selectedTypes.insert(option)
                                    }
                                }
                            } label: {
                                Text(option)
                                    .appFont()
                                    .multilineTextAlignment(.center)
                                    .lineLimit(nil)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(
                                                isSelected
                                                ? Color.accentColor.opacity(0.25)
                                                : (colorScheme == .dark
                                                   ? Color(.secondarySystemBackground)
                                                   : Color(.systemGray6))
                                            )
                                    )
                                    .foregroundColor(isSelected ? Color.accentColor : .primary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(
                                                isSelected
                                                ? Color.accentColor
                                                : (colorScheme == .dark
                                                   ? Color.white.opacity(0.20)
                                                   : Color.gray.opacity(0.30)),
                                                lineWidth: 1
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                    
                    // Custom types selected
                    if selectedTypes.contains("Other") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                TextField("Enter Custom Type", text: $otherTypeInput)
                                    .appFont()
                                Button {
                                    let trimmed = otherTypeInput.trimmingCharacters(in: .whitespaces)
                                    if !trimmed.isEmpty && !otherTypes.contains(trimmed) {
                                        withAnimation(.easeInOut) {
                                            otherTypes.append(trimmed)
                                        }
                                        otherTypeInput = ""
                                    }
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.accentColor)
                                        .font(.title3)
                                }
                                .disabled(otherTypeInput.trimmingCharacters(in: .whitespaces).isEmpty)
                                .appFont(weight: .semibold)
                                .buttonStyle(.plain)
                            }
                        }
                        // Display custom types as removable chips
                        if !otherTypes.isEmpty {
                            StackLayout(spacing: 8) {
                                ForEach(otherTypes, id: \.self) { custom in
                                    HStack(spacing: 4) {
                                        Text(custom).appFont()
                                        Spacer()
                                        Button {
                                            withAnimation(.easeInOut) {
                                                otherTypes.removeAll { $0 == custom }
                                            }
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(
                                                Color.accentColor.opacity(0.25)
                                            )
                                    )
                                    .foregroundColor(Color.accentColor)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(
                                                Color.accentColor,
                                                lineWidth: 1
                                            )
                                    )
                                    .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            // Navigation + Save Button
            .navigationTitle("Edit Medication")
            .appFont(weight: .semibold)
            .toolbar {
                // Save Changes
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let dosageString = "\(dosageAmountText) \(dosageUnit)"
                        
                        // update the existing medication in place
                        medication.name = name
                        medication.dosage = dosageString
                        medication.intervalHours = intervalHours
                        medication.ingredient = ingredients
                        medication.type = finalTypes
                        medication.med_description = description
                        medication.maxDose = hasLimit ? calculatedMaxDose : 0
                        medication.maxUnit = hasLimit ? calculatedMaxUnit : 0
                        
                        do {
                            try context.save()
                            print("Updated: \(medication.name)")
                        } catch {
                            print("Save failed: \(error)")
                        }
                        
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosageAmountText.isEmpty || Int(dosageAmountText) == nil)
                    .appFont(weight: .bold)
                }
                // Cancel Changes
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .appFont()
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserMedication.self, configurations: config)
    
    let med = UserMedication(
        name: "Ibuprofen",
        ingredient: ["Ibuprofen"],
        type: ["Pain", "Fever","Throat","Stomach","Congestion"],
        dosage: "400 mg",
        intervalHours: 6,
        maxDose: 4,
        maxUnit: 1600,
        med_description: "Take with food."
    )
    container.mainContext.insert(med)
    
    return EditMedView(medication: med)
        .modelContainer(container)
        .environmentObject(FontManager())
}
