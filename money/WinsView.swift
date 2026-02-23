import SwiftUI
import SwiftData
import UIKit

struct WinsView: View {
    @Query(filter: #Predicate<WaitingItem> { item in
        item.statusRaw == "won"
    }, sort: \WaitingItem.addedAt, order: .reverse) private var wonItems: [WaitingItem]
    
    @Query private var allItems: [WaitingItem]
    
    @State private var animatedTotalSaved: Double = 0
    
    // MARK: - Computed Properties
    private var totalSaved: Double {
        wonItems.reduce(0) { $0 + $1.price }
    }
    
    private var totalHoursSaved: Double {
        wonItems.reduce(0) { $0 + $1.priceInHours }
    }
    
    private var averageWaitTimeHours: Double {
        guard !wonItems.isEmpty else { return 0 }
        let totalSeconds = wonItems.compactMap { item -> TimeInterval? in
            guard let decisionDate = item.decisionMadeAt else { return nil }
            return decisionDate.timeIntervalSince(item.addedAt)
        }.reduce(0, +)
        return (totalSeconds / Double(wonItems.count)) / 3600
    }
    
    private var killRate: Double {
        guard !allItems.isEmpty else { return 0 }
        return (Double(wonItems.count) / Double(allItems.count)) * 100
    }
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appNavy.ignoresSafeArea()
                
                if wonItems.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.xl) {
                            heroContent
                            statsRow
                            opportunityCostCard
                            winsList
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.md)
                        .padding(.bottom, Spacing.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Wins")
                        .font(Typography.displaySmall)
                        .foregroundColor(.appCream)
                }
            }
        }
        .onAppear {
            let target = totalSaved
            let duration: TimeInterval = 1.5
            let fps: TimeInterval = 60
            let totalSteps = Int(duration * fps)
            let stepDelay = duration / Double(totalSteps)
            let increment = target / Double(totalSteps)
            
            var currentStep = 0
            
            Timer.scheduledTimer(withTimeInterval: stepDelay, repeats: true) { timer in
                currentStep += 1
                animatedTotalSaved += increment
                
                if currentStep >= totalSteps {
                    animatedTotalSaved = target
                    timer.invalidate()
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var emptyStateView: some View {
        VStack(spacing: Spacing.md) {
            Text("🏆")
                .font(.system(size: 80))
            
            Text("No wins yet.\nYour first save is coming. 💪")
                .font(Typography.displaySmall)
                .foregroundColor(.appCream)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.xxl)
    }
    
    private var heroContent: some View {
        VStack(spacing: Spacing.md) {
            Text("Money Not Wasted")
                .font(Typography.bodySmall)
                .foregroundColor(Color.appAmber.opacity(0.8))
                .textCase(.uppercase)
            
            Text(formatCurrency(animatedTotalSaved))
                .font(Typography.displayLarge)
                .foregroundColor(.appCream)
                .contentTransition(.numericText())
            
            Text("= \(String(format: "%.1f", totalHoursSaved)) hours of your life, reclaimed")
                .font(Typography.bodySmall)
                .foregroundColor(Color.appCream.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.lg)
                .fill(Color.appNavyMid)
                .shadow(color: Color.appAmber.opacity(0.15), radius: 20, x: 0, y: 0)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.lg)
                .stroke(Color.appAmber.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var statsRow: some View {
        HStack(spacing: Spacing.md) {
            statCard(title: "Impulses\nDefeated", value: "\(wonItems.count)")
            statCard(title: "Avg Wait\nTime", value: "\(String(format: "%.1f", averageWaitTimeHours))h")
            statCard(title: "Kill Rate", value: "\(Int(killRate))%")
        }
    }
    
    private func statCard(title: String, value: String) -> some View {
        VStack(spacing: Spacing.xs) {
            Text(value)
                .font(Typography.displayMedium)
                .foregroundColor(.appAmber)
            
            Text(title)
                .font(.system(size: 11, weight: .regular, design: .default))
                .foregroundColor(Color.appCream.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.md)
        .padding(.horizontal, Spacing.xs)
        .appCardStyle()
    }
    
    private var opportunityCostCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("If you'd invested that money instead...")
                .font(Typography.bodyLarge)
                .foregroundColor(.appCream)
            
            VStack(spacing: Spacing.sm) {
                opportunityRow(years: 1, amount: totalSaved * pow(1.07, 1))
                Divider().background(Color.white.opacity(0.1))
                opportunityRow(years: 5, amount: totalSaved * pow(1.07, 5))
                Divider().background(Color.white.opacity(0.1))
                opportunityRow(years: 10, amount: totalSaved * pow(1.07, 10))
            }
        }
        .padding(Spacing.lg)
        .appCardStyle()
    }
    
    private func opportunityRow(years: Int, amount: Double) -> some View {
        HStack {
            Text("\(years) Year\(years > 1 ? "s" : "")")
                .font(Typography.bodySmall)
                .foregroundColor(Color.appCream.opacity(0.7))
            
            Spacer()
            
            Text(formatCurrency(amount))
                .font(Typography.monoTimer)
                .foregroundColor(.appSage)
        }
    }
    
    private var winsList: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Victory Log")
                .font(Typography.bodyLarge)
                .foregroundColor(.appCream)
                .padding(.top, Spacing.sm)
            
            LazyVStack(spacing: Spacing.md) {
                ForEach(wonItems) { item in
                    winCard(for: item)
                }
            }
        }
    }
    
    private func winCard(for item: WaitingItem) -> some View {
        HStack(spacing: Spacing.md) {
            // Image Thumbnail
            if let imageData = item.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
            } else {
                RoundedRectangle(cornerRadius: CornerRadius.sm)
                    .fill(Color.appNavyLight)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "bag.fill")
                            .foregroundColor(Color.appCream.opacity(0.3))
                            .font(.system(size: 24))
                    )
            }
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(Typography.bodyLarge)
                    .foregroundColor(.appCream)
                    .lineLimit(1)
                
                Text("Saved \(formatCurrency(item.price))")
                    .font(Typography.bodySmall)
                    .foregroundColor(.appSage)
                
                HStack(spacing: 4) {
                    Text(formatDate(item.decisionMadeAt ?? Date()))
                    Text("•")
                    Text("Waited \(formatWaitTime(item))")
                }
                .font(.system(size: 11))
                .foregroundColor(Color.appCream.opacity(0.5))
            }
            
            Spacer()
            
            // Badge
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(.appSage)
        }
        .padding(Spacing.md)
        .appCardStyle()
    }
    
    // MARK: - Formatters
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "₹\(Int(amount))"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatWaitTime(_ item: WaitingItem) -> String {
        guard let decisionDate = item.decisionMadeAt else { return "Unknown" }
        let hours = decisionDate.timeIntervalSince(item.addedAt) / 3600
        return "\(String(format: "%.1f", hours))h"
    }
}
