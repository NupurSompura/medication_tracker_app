<H1> MedMinder - A Medication Tracker App </H1>
A SwiftUI + SwiftData iOS application for managing medications, scheduling reminders, adherence tracking, and receiving notifications.

<H2> Features: </H2>

- Add, Edit, and Track Medications
- Create Custom Medications
- Weekly Schedules and Interval based Reminders
- Custom Alarm Sound for Notifications
- Snooze Button on Notification
- Streak Tracking on Dashboard
- Custom Fonts (Quicksand)
- SwiftData Persistence

<H2> Requirements: </H2>

- Xcode 15 or late
- iOS 17 or later
- macOS with Xcode Installed
- Must have a Apple Account
- A physical iOS device recommended for testing notifications

<H2> How to Run the Project: </H2>

1. Clone the repository

    `git clone https://github.com/NupurSompura/medication_tracker_app.git`

2. Open the Project in Xcode

    `Medication Tracker App.xcodeproj`

3. Allow Xcode to resolve package (if needed)
    - This will happen automatically

<H3> Option A - Run using Simulator: </H3>

  1. Select a Device to Simulate the App
  2. Run the Application (click Play or Run Button)
  3. App will automatically open in Simulator

Note: Notifications will not work in the simulator

<H3> Option B - Run on a physical Device: </H3>

  1. Connect iOS device to MacOS
  2. Trust the device if prompted
  3. Select physical device as the run target
  4. Run the Application
  5. Xcode will install the app on the device

  <H4> You may need to: </H4>
  
  - Approve the developer certificate in

      `Settings -> General -> VPN & Device Management`
  - Allow Xcode to use Apple account for signing

Once installed, App can be selected like any other

<H2> First-Time Setup Inside the App </H2>

  - App will request Notification and Time-Sensitive Alert Permissions
  - Tap Allow so reminders can function
  - Custom alarms sounds only play on a physical device
