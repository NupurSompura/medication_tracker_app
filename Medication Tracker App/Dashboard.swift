//
//  Dashboard.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/23/26.
//

import SwiftUI

struct Dashboard: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing:24) {
                Text("Dashboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Due Medications")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct DashboardCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 120, height: 100)
        .background(Color.blue.opacity(0.20))
    }
}

#Preview {
    Dashboard()
}
