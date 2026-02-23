import SwiftUI
import SwiftData
import UIKit

struct ContentView: View {
    var body: some View {
        TabView {
            WaitingRoomView()
                .tabItem { Label("Waiting", systemImage: "hourglass") }
            WinsView()
                .tabItem { Label("Wins", systemImage: "trophy") }
            Text("Dashboard View")
                .tabItem { Label("Dashboard", systemImage: "chart.bar") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.appAmber)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.appNavyMid)
            appearance.shadowColor = UIColor(Color.white.opacity(0.08))
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.appCream.opacity(0.5))
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(Color.appCream.opacity(0.5))]
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.appAmber)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.appAmber)]
            UITabBar.appearance().standardAppearance = appearance
            if #available(iOS 15.0, *) {
                UITabBar.appearance().scrollEdgeAppearance = appearance
            }
            NotificationManager.shared.requestPermission()
        }
    }
}
