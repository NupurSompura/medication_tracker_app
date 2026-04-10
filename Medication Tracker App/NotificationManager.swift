//
//  NotificationManager.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 4/9/26.
//

import UserNotifications

struct NotificationManager {
    
    // schedule a repeating notification
    static func scheduleNotification(for med: ActiveMedication, testMode: Bool = false) {
        let content = UNMutableNotificationContent()
        content.title = "Take \(med.name)"
        content.body = "Take your medicine on time!"
        content.sound = UNNotificationSound.defaultCritical
        content.interruptionLevel = .timeSensitive
        
        //testing: 1 hr - 1 min
        let intervalSeconds = testMode
        ? Double(med.intervalHours) * 60
        : Double(med.intervalHours) * 3600
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: intervalSeconds, repeats: true)
        
        let request = UNNotificationRequest(identifier: med.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error adding notification request: \(error.localizedDescription)")
            } else {
                let unit = testMode ? "minutes" : "hours"
                print("Notification scheduled for every \(med.intervalHours) \(unit)")
            }
        }
    }
    
    // cancel a notification
    static func cancelNotification(for med: ActiveMedication) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [med.id.uuidString])
        print("Notification for \(med.name) cancelled")
    }
    
    //cancel all pending notif
    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("All notifications cancelled")
    }
}
