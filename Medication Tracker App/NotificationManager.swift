//
//  NotificationManager.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 4/9/26.
//

import UserNotifications

// Centralized manager for all medication reminder notifications
// Handles scheduling, snoozing, canceling, and applying user preferences
struct NotificationManager {
    // user settings
    // values are pulled from UserDefaults so the user can customize behavior.
    private static var remindersEnabled: Bool {
        UserDefaults.standard.bool(forKey: "reminderEnabled")
    }
    private static var soundEnabled: Bool {
        UserDefaults.standard.bool(forKey: "reminderSound")
    }
    
    private static var leadTimeMinutes: Int {
        UserDefaults.standard.integer(forKey: "reminderLeadTime")
    }
    
    private static var playOnSilent: Bool {
        UserDefaults.standard.bool(forKey: "playOnSilent")
    }
    
    // Applies lead-time to a given time
    private static func applyLeadTime(to components: DateComponents) -> DateComponents {
        guard leadTimeMinutes > 0 else { return components }
        var adjusted = DateComponents()
        adjusted.weekday = components.weekday
        // Convert hour/minute → total minutes, subtract lead time, wrap around 24h
        let totalMinutes = (components.hour ?? 0) * 60 + (components.minute ?? 0) - leadTimeMinutes
        adjusted.hour = ((totalMinutes / 60) + 24) % 24
        adjusted.minute = ((totalMinutes % 60) + 60) % 60
        return adjusted
    }
    
    // Schedules notifications for an ActiveMedication based on: testMode, weekly schedule, and intervalHours
    // schedule a repeating notification
    static func scheduleNotification(for med: ActiveMedication, testMode: Bool = false) {
        cancelNotification(for: med)
        
        guard remindersEnabled else {
            print("Reminders disabled, skipping notification for \(med.name)")
            return
        }
        
        if testMode {
            // testmode: fires every intervalHours (in minutes)
            let content = UNMutableNotificationContent()
            content.title = "Take \(med.name)"
            content.body = "Take your medicine on time!"
            content.sound = soundEnabled
                ? (playOnSilent
                   ? UNNotificationSound.defaultCriticalSound(withAudioVolume: 1.0)
                   : UNNotificationSound(named: UNNotificationSoundName("alarm.wav")))
            : nil
            content.interruptionLevel = .timeSensitive
            content.userInfo = ["medID": med.id.uuidString]
            content.categoryIdentifier = "MEDICATION_REMINDER"
            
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
        // Scheduled Days + Times
        } else if !med.scheduleDays.isEmpty && !med.scheduleTimes.isEmpty {
            for (index, time) in med.scheduleTimes.enumerated() {
                let timeComponents = Calendar.current.dateComponents([.hour, .minute], from: time)
                
                for day in med.scheduleDays {
                    let content = UNMutableNotificationContent()
                    content.title = "Take \(med.name)"
                    content.body = "Take your medicine on time!"
                    content.sound = soundEnabled
                        ? (playOnSilent
                           ? UNNotificationSound.defaultCriticalSound(withAudioVolume: 1.0)
                           : UNNotificationSound(named: UNNotificationSoundName("alarm.wav")))
                    : nil
                    content.interruptionLevel = .timeSensitive
                    content.userInfo = ["medID": med.id.uuidString]
                    content.categoryIdentifier = "MEDICATION_REMINDER"
                    
                    // Build weekday + time components
                    var components = DateComponents()
                    components.weekday = day + 1
                    components.hour = timeComponents.hour
                    components.minute = timeComponents.minute
                    
                    // Apply lead-time offset
                    let adjustedComponents = applyLeadTime(to: components)
                    
                    let trigger = UNCalendarNotificationTrigger (
                        dateMatching: adjustedComponents,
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
                            print("Notification set for \(med.name) — day \(day) at \(adjustedComponents.hour ?? 0):\(String(format: "%02d", adjustedComponents.minute ?? 0))")
                        }
                    }
                }
            }
            
        } else {
            // no schedule set, use interval hours
            let content = UNMutableNotificationContent()
            content.title = "Take \(med.name)"
            content.body = "Take your medicine on time!"
            content.sound = soundEnabled
                ? (playOnSilent
                   ? UNNotificationSound.defaultCriticalSound(withAudioVolume: 1.0)
                   : UNNotificationSound(named: UNNotificationSoundName("alarm.wav")))
            : nil
            content.interruptionLevel = .timeSensitive
            content.userInfo = ["medID": med.id.uuidString]
            content.categoryIdentifier = "MEDICATION_REMINDER"
            
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: max(60, Double(med.intervalHours) * 3600 - Double(leadTimeMinutes) * 60),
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
    
    // Notification Categories
    static func registerNotificationCategories() {
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE", title: "Snooze", options: []
        )
        
        let medicationCategory = UNNotificationCategory(
            identifier: "MEDICATION_REMINDER", actions: [snoozeAction], intentIdentifiers: [], options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([medicationCategory])
    }
    
    // Snooze Button Logic
    static func scheduleSnoozeNotification(for medID: String, medName: String) {
        let snoozeDuration = UserDefaults.standard.integer(forKey: "snoozeDuration")
        let delay = snoozeDuration > 0 ? snoozeDuration: 5
        
        let content = UNMutableNotificationContent()
        content.title = "Take \(medName)"
        content.body = "Snoozed Reminder - take your medicine"
        content.sound = soundEnabled
            ? (playOnSilent
               ? UNNotificationSound.defaultCriticalSound(withAudioVolume: 1.0)
               : UNNotificationSound(named: UNNotificationSoundName("alarm.wav")))
        : nil
        content.interruptionLevel = .timeSensitive
        content.userInfo = ["medID": medID]
        content.categoryIdentifier = "MEDICATION_REMINDER"
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: Double(delay) * 60, repeats: false
        )
        
        let identifer = "\(medID)-snooze"
        
        // Remove any existing snooze for this med
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifer])
        
        let request = UNNotificationRequest(
            identifier: identifer, content: content, trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error Scheduling Snooze: \(error.localizedDescription)")
            } else {
                print("Snooze Scheduled for \(medName) in \(delay) minutes")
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
