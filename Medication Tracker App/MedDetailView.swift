//
//  MedDetailView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import SwiftUI

struct MedDetailView: View {
    @EnvironmentObject var fontManager: FontManager
    
    let medication: Medication
    
    var body: some View {
        VStack(spacing: 20) {
            Text(medication.name)
                .appFont(weight: .bold)
                .font(.largeTitle)
            
            Text("Dosage: \(medication.dosage)")
                .appFont()
            
            Text("Every: \(medication.intervalHours) Hours")
                .appFont()
            
            Text(medication.description)
                .appFont()
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}
