//
//  MedDetailView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import SwiftUI

struct MedDetailView: View {
    
    let medication: Medication
    
    var body: some View {
        VStack(spacing: 20) {
            Text(medication.name)
                .font(.largeTitle)
                .bold()
            
            Text("Dosage: \(medication.dosage)")
            
            Text(medication.description)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}
