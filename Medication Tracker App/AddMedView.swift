//
//  AddMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/1/26.
//

import SwiftUI
import UserNotifications

struct AddMedView: View {
    // testing only
    let medication = Medication(
        id: 1,
        name: "Acetaminophen",
        dosage: "500 mg",
        intervalHours: 4,
        description: "Pain reliever"
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(medication.name)
                    .font(.largeTitle)
                    .bold()

                Text("Dosage: \(medication.dosage)")

                Text(medication.description)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button("Take Now") {
                    scheduleNotification(for: medication)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Add Medication")
            .onAppear {
                requestNotificationPermission()
            }
        }
    }
    
    // request permission for notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound,. badge]) {
            granted, error in
            if granted {
                print("Notifications allowed")
            }
            else {
                print("Notifications denied")
            }
            if let error = error {
                print("Notification error:", error)
            }
        }
    }
    // schedule notification
    func scheduleNotification (for med: Medication) {
       let content = UNMutableNotificationContent()
        content.title = "Time to take \(med.name)"
        content.body = "Take your \(med.dosage) now"
        content.sound = .default
        
        // testing for 5 secs
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        
        let request = UNNotificationRequest (
            identifier: med.name,
            content: content,
            trigger: trigger
        )
        

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error adding notification:", error)
            }
            else {
                print( "Notification added successfully for \(med.name) in 5 seconds")
            }
        }
    }
}

#Preview {
    AddMedView()
}
