/*
 WARNING - APP ICON ASSETS REQUIRED
 Before submitting to the App Store or running on a physical device,
 you must provide an AppIcon in Assets.xcassets.
 
 Required Sizes (1024x1024 recommended):
 - iOS App: 20pt (2x, 3x), 29pt (2x, 3x), 40pt (2x, 3x), 60pt (2x, 3x)
 - App Store: 1024pt (1x)
 */

import SwiftUI
import SwiftData

@main
struct TheWaitingRoomApp: App {
    // Configure the shared SwiftData container
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WaitingItem.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
