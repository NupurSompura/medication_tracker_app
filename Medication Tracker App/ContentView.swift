//
//  ContentView.swift
//  Medication Tracker App
//
//  Created by Nupur on 2/17/26.
//  Edited by Francis on 02/20/26.

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Home")
                    .font(Font.largeTitle)
                    .bold()
                
                NavigationLink("Go to Dashboard") {
                    Dashboard()
                }
                .buttonStyle(.borderedProminent)
            }
            .navigationTitle("Hello Tiger!")
        }
    }
}

#Preview {
    ContentView()
}
