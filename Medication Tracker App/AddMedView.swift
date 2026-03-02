//
//  AddMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/1/26.
//

import SwiftUI

struct AddMedView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("This will be the Add Medication Screen")
                    .font(Font.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
            }
            .navigationTitle("Add Medication")
        }
    }
}

#Preview {
    AddMedView()
}
