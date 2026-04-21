//
//  NotificationManager.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 4/9/26.
//

import UserNotifications

struct NotificationManager {
    
    // user settings
    private static var remindersEnabled: Bool {
        UserDefaults.standard.bool(forKey: "reminderEnabled")
    }
    private static var soundEnabled: Bool {
        UserDefaults.standard.bool(forKey: "reminderSound")
    }
    
    // schedule a repeating notification
    static func scheduleNotification(for med: ActiveMedication, testMode: Bool = false) {
        cancelNotification(for: med)
        
        if testMode {
            // testmode: fires every intervalHours
            let content = UNMutableNotificationContent()
            content.title = "Take \(med.name)"
            content.body = "Take your medicine on time!"
            content.sound = soundEnabled ? UNNotificationSound.default : nil
            content.interruptionLevel = .timeSensitive
            content.userInfo = ["medID": med.id.uuidString]
            
            let trigger = UNTimeIntervalNotificationTrigger (
                timeInterval: Double(med.intervalHours) * 60,
                repeats: true
            )
            
            let request = UNNotificationRequest (
                identifier: med.id.uuidString, content: content, trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error adding notification request: \(error.localizedDescription)")
                }
                else {
                    print("Test mode: Notification scheduled for every \(med.intervalHours) minutes")
                }
            }
            
        } else if !med.scheduleDays.isEmpty && !med.scheduleTimes.isEmpty {
            for (index, time) in med.scheduleTimes.enumerated() {
                let timeComponents = Calendar.current.dateComponents([.hour, .minute], from: time)
                
                for day in med.scheduleDays {
                    let content = UNMutableNotificationContent()
                    content.title = "Take \(med.name)"
                    content.body = "Take your medicine on time!"
                    content.sound = soundEnabled ? UNNotificationSound.default : nil
                    content.interruptionLevel = .timeSensitive
                    content.userInfo = ["medID": med.id.uuidString]
                    
                    var components = DateComponents()
                    components.weekday = day + 1
                    components.hour = timeComponents.hour
                    components.minute = timeComponents.minute
                    
                    let trigger = UNCalendarNotificationTrigger (
                        dateMatching: components,
                        repeats: true
                    )
                    
                    // unique identifier per day + time combo
                    let identifier = "\(med.id.uuidString)-day\(day)-time\(index)"
                    
                    let request = UNNotificationRequest(
                        identifier: identifier,
                        content: content,
                        trigger: trigger
                    )
                    
                    UNUserNotificationCenter.current().add(request) { error in
                        if let error = error {
                            print("Error scheduling notification: \(error)")
                        }
                        else {
                            print("Notification set for \(med.name) — day \(day) at \(timeComponents.hour ?? 0):\(String(format: "%02d", timeComponents.minute ?? 0))")
                        }
                    }
                }
            }
            
        } else {
            // no schedule set, use interval hours
            let content = UNMutableNotificationContent()
            content.title = "Take \(med.name)"
            content.body = "Take your medicine on time!"
            content.sound = soundEnabled ? UNNotificationSound.default : nil
            content.interruptionLevel = .timeSensitive
            content.userInfo = ["medID": med.id.uuidString]
            
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: Double(med.intervalHours) * 3600,
                repeats: true
            )
            
            let request = UNNotificationRequest(
                identifier: med.id.uuidString,
                content: content,
                trigger: trigger
            )
        
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    print("Fallback notification scheduled every \(med.intervalHours) hours")
                }
            }
        }
    }
                    
    // cancel a notification
    static func cancelNotification(for med: ActiveMedication) {
        var identifiers = [med.id.uuidString]
        
        //cancel all identifiers
        for (index, _) in med.scheduleTimes.enumerated() {
            for day in med.scheduleDays {
                identifiers.append("\(med.id.uuidString)-day\(day)-time\(index)")
            }
        }
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("Notification for \(med.name) cancelled")
    }
    
    //cancel all pending notif
    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("All notifications cancelled")
    }
}
