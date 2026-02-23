import SwiftUI
import SwiftData
import UIKit
import UserNotifications

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allItems: [WaitingItem]
    
    // User Defaults bindings
    @AppStorage("hourlyWage") private var hourlyWage: Double = 0.0
    @AppStorage("currencySymbol") private var currencySymbol: String = "₹"
    @AppStorage("waitingHours") private var waitingHours: Int = 48
    @AppStorage("hardcoreMode") private var hardcoreMode: Bool = false
    
    @State private var showingResetAlert = false
    @State private var hourlyWageText: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appNavy.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        
                        // PROFILE
                        settingsSection(title: "Your Profile") {
                            VStack(alignment: .leading, spacing: Spacing.md) {
                                HStack {
                                    Text("Hourly Wage (After-tax)")
                                        .font(Typography.bodyLarge)
                                        .foregroundColor(.appCream)
                                    Spacer()
                                    
                                    HStack(spacing: 4) {
                                        Text(currencySymbol)
                                            .foregroundColor(.appCream)
                                        TextField("0.0", text: $hourlyWageText)
                                            .keyboardType(.decimalPad)
                                            .foregroundColor(.appAmber)
                                            .multilineTextAlignment(.trailing)
                                            .frame(width: 80)
                                            .onChange(of: hourlyWageText) { _, newValue in
                                                if let val = Double(newValue) {
                                                    hourlyWage = val
                                                }
                                            }
                                    }
                                }
                                
                                Divider().background(Color.white.opacity(0.1))
                                
                                HStack {
                                    Text("Currency")
                                        .font(Typography.bodyLarge)
                                        .foregroundColor(.appCream)
                                    Spacer()
                                    Picker("Currency", selection: $currencySymbol) {
                                        Text("₹").tag("₹")
                                        Text("$").tag("$")
                                        Text("€").tag("€")
                                        Text("£").tag("£")
                                    }
                                    .tint(.appAmber)
                                }
                            }
                        }
                        
                        // WAITING PERIOD
                        settingsSection(title: "Rules") {
                            VStack(alignment: .leading, spacing: Spacing.md) {
                                HStack {
                                    Text("Default Wait Time")
                                        .font(Typography.bodyLarge)
                                        .foregroundColor(.appCream)
                                    Spacer()
                                    Picker("Wait Time", selection: $waitingHours) {
                                        Text("24 hrs").tag(24)
                                        Text("48 hrs").tag(48)
                                        Text("72 hrs").tag(72)
                                        Text("7 days").tag(168)
                                    }
                                    .tint(.appAmber)
                                }
                                
                                Text("Only affects newly added items.")
                                    .font(Typography.bodySmall)
                                    .foregroundColor(Color.appCream.opacity(0.5))
                            }
                        }
                        
                        // HARDCORE MODE
                        settingsSection(title: "Hardcore Mode") {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Toggle(isOn: $hardcoreMode) {
                                    Text("Pulse checks bypass Focus Mode")
                                        .font(Typography.bodyLarge)
                                        .foregroundColor(.appCream)
                                }
                                .tint(.appAmber)
                                
                                if hardcoreMode {
                                    Text("Notifications will interrupt Focus Modes (Critical Alerts).")
                                        .font(Typography.bodySmall)
                                        .foregroundColor(.appCrimson)
                                }
                            }
                        }
                        
                        // RESET
                        Button(action: { showingResetAlert = true }) {
                            Text("Reset Everything")
                                .font(Typography.bodyLarge)
                                .foregroundColor(.appCrimson)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.md)
                                .background(Color.appCrimson.opacity(0.1))
                                .cornerRadius(CornerRadius.md)
                        }
                        .padding(.horizontal, Spacing.lg)
                        .confirmationDialog(
                            "Delete all items and wins history? This cannot be undone.",
                            isPresented: $showingResetAlert,
                            titleVisibility: .visible
                        ) {
                            Button("Delete Everything", role: .destructive, action: resetAll)
                            Button("Cancel", role: .cancel) {}
                        }
                        
                        // ABOUT
                        VStack(spacing: Spacing.sm) {
                            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                                Text("The Waiting Room v\(version)")
                                    .font(Typography.bodySmall)
                                    .foregroundColor(Color.appCream.opacity(0.5))
                            }
                            
                            Text("Everything stays on your device. We never collect or sell your data. Ever.")
                                .font(Typography.bodySmall)
                                .foregroundColor(.appSage)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, Spacing.xl)
                        }
                        .padding(.top, Spacing.lg)
                        
                    }
                    .padding(.vertical, Spacing.xl)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(Typography.displaySmall)
                        .foregroundColor(.appCream)
                }
            }
            .onAppear {
                if hourlyWage > 0 {
                    hourlyWageText = String(format: "%.0f", hourlyWage)
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(title.uppercased())
                .font(Typography.bodySmall)
                .foregroundColor(Color.appCream.opacity(0.5))
                .padding(.horizontal, Spacing.lg)
            
            content()
                .padding(Spacing.lg)
                .background(Color.appNavyMid)
        }
    }
    
    private func resetAll() {
        for item in allItems {
            modelContext.delete(item)
        }
        
        // Also clear out user defaults if you want "Everything", but requirements said "delete all WaitingItems"
        // Let's also reset the notification center
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
