import SwiftUI
import SwiftData
import UIKit

struct WaitingRoomView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<WaitingItem> { item in
        item.statusRaw == "waiting"
    }, sort: \WaitingItem.addedAt, order: .reverse) private var waitingItems: [WaitingItem]
    
    @State private var showingToast = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appNavy.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // HEADER
                    HStack {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("The Waiting Room")
                                .font(Typography.displaySmall)
                                .foregroundColor(.appCream)
                            
                            Text("Your financial bouncer 🛡️")
                                .font(Typography.bodySmall)
                                .foregroundColor(Color.appCream.opacity(0.5))
                        }
                        
                        Spacer()
                        
                        NavigationLink(destination: AddItemView()) {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.appAmber)
                                .padding(Spacing.sm)
                                .background(Color.appNavyLight)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)
                    .padding(.bottom, Spacing.lg)
                    
                    // LIST
                    if waitingItems.isEmpty {
                        Spacer()
                        VStack(spacing: Spacing.md) {
                            Text("🛡️")
                                .font(.system(size: 80))
                            Text("Nothing waiting.\nYour wallet is safe.")
                                .font(Typography.displaySmall)
                                .foregroundColor(.appCream)
                                .multilineTextAlignment(.center)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: Spacing.md) {
                                ForEach(Array(waitingItems.enumerated()), id: \.element.id) { index, item in
                                    WaitingItemCard(item: item, onWon: {
                                        markAsWon(item)
                                    })
                                    .transition(.asymmetric(
                                        insertion: .opacity.combined(with: .move(edge: .bottom).animation(.easeOut.delay(Double(index) * 0.08))),
                                        removal: .opacity
                                    ))
                                }
                            }
                            .padding(.horizontal, Spacing.lg)
                            .padding(.bottom, Spacing.xxl)
                        }
                    }
                }
            }
            .overlay(
                // Toast
                VStack {
                    if showingToast {
                        Text("Decision saved! 🎉")
                            .font(Typography.bodyLarge)
                            .foregroundColor(.appNavy)
                            .padding(.vertical, Spacing.sm)
                            .padding(.horizontal, Spacing.lg)
                            .background(Color.appSage)
                            .cornerRadius(CornerRadius.pill)
                            .shadow(radius: 5)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .zIndex(1)
                    }
                    Spacer()
                }
                .padding(.top, Spacing.md)
                .animation(.spring(), value: showingToast)
            )
        }
        .tint(.appAmber) // Navigation back button color
    }
    
    private func markAsWon(_ item: WaitingItem) {
        withAnimation {
            item.status = .won
            item.decisionMadeAt = Date()
            
            NotificationManager.shared.cancelNotifications(for: item)
            
            // Show toast
            showingToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation {
                    showingToast = false
                }
            }
        }
    }
}

struct WaitingItemCard: View {
    let item: WaitingItem
    let onWon: () -> Void
    
    @State private var isRemoving = false
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            HStack(alignment: .top, spacing: Spacing.md) {
                // Image or Placeholder
                if let imageData = item.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
                } else {
                    RoundedRectangle(cornerRadius: CornerRadius.md)
                        .fill(Color.appNavyLight)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "bag.fill")
                                .foregroundColor(Color.appCream.opacity(0.3))
                                .font(.system(size: 30))
                        )
                }
                
                // Item Details
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(item.name)
                        .font(Typography.bodyLarge)
                        .foregroundColor(.appCream)
                        .lineLimit(2)
                    
                    HStack(alignment: .bottom, spacing: Spacing.xs) {
                        Text(formatPrice(item.price))
                            .font(Typography.bodyLarge)
                            .foregroundColor(.appAmber)
                        
                        Text("= \(String(format: "%.1f", item.priceInHours)) hrs of your life")
                            .font(Typography.bodySmall)
                            .foregroundColor(Color.appCream.opacity(0.6))
                    }
                    
                    Spacer(minLength: 0)
                    
                    CountdownBadge(addedAt: item.addedAt)
                }
                Spacer()
            }
            
            // Action Buttons
            if item.isUnlocked {
                HStack(spacing: Spacing.md) {
                    Button(action: handleWon) {
                        Text("I Don't Want It")
                            .font(Typography.bodyLarge)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.sm)
                            .background(Color.appSage)
                            .foregroundColor(.appNavy)
                            .cornerRadius(CornerRadius.md)
                            .scaleEffect(isPressed ? 0.96 : 1.0)
                            .animation(.easeInOut(duration: 0.1), value: isPressed)
                    }
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged({ _ in isPressed = true })
                            .onEnded({ _ in isPressed = false })
                    )
                    
                    NavigationLink(destination: ReflectionGateView(item: item)) {
                        Text("I Still Want It")
                            .font(Typography.bodyLarge)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.sm)
                            .background(Color.appAmber)
                            .foregroundColor(.appNavy)
                            .cornerRadius(CornerRadius.md)
                    }
                }
            } else {
                Button(action: {}) {
                    Text("Waiting... 🔒")
                        .font(Typography.bodyLarge)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.appNavyLight)
                        .foregroundColor(Color.appCream.opacity(0.5))
                        .cornerRadius(CornerRadius.md)
                }
                .disabled(true)
            }
        }
        .padding(Spacing.md)
        .appCardStyle()
        .overlay(
            Rectangle()
                .fill(Color.appAmber)
                .frame(width: 3)
                .cornerRadius(1.5, corners: [.topLeft, .bottomLeft]),
            alignment: .leading
        )
        .overlay(
            ZStack {
                if isRemoving {
                    Color.appSage.opacity(0.8)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.appNavy)
                }
            }
            .cornerRadius(20)
            .opacity(isRemoving ? 1.0 : 0.0)
        )
        .scaleEffect(isRemoving ? 0.0 : 1.0)
        .frame(height: isRemoving ? 0 : nil)
        .opacity(isRemoving ? 0.0 : 1.0)
    }
    
    private func handleWon() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isRemoving = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onWon()
        }
    }
    
    private func formatPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: price)) ?? "₹\(Int(price))"
    }
}

// MARK: - Custom Corner Radius

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

// MARK: - Countdown Badge

struct CountdownBadge: View {
    let addedAt: Date
    @State private var timeRemainingText: String = ""
    @State private var isReady: Bool = false
    @State private var isPulsing: Bool = false
    @State private var pulseOpacity: Double = 1.0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        Group {
            if isReady {
                Text("Ready ✅")
                    .font(Typography.monoTimer)
                    .foregroundColor(.appNavy)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(Color.appSage)
                    .cornerRadius(CornerRadius.pill)
            } else {
                Text("\(timeRemainingText) left")
                    .font(Typography.monoTimer)
                    .foregroundColor(isPulsing ? .appCream : .appNavy)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(isPulsing ? Color.appCrimson : Color.appAmber)
                    .cornerRadius(CornerRadius.pill)
                    .scaleEffect(isPulsing ? pulseOpacity : 1.0)
                    .animation(isPulsing ? Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .default, value: pulseOpacity)
            }
        }
        .onAppear(perform: updateTime)
        .onReceive(timer) { _ in
            updateTime()
        }
    }
    
    private func updateTime() {
        let unlockDate = addedAt.addingTimeInterval(48 * 3600)
        let timeRemaining = unlockDate.timeIntervalSinceNow
        
        if timeRemaining <= 0 {
            isReady = true
            timeRemainingText = "00:00:00"
            isPulsing = false
            pulseOpacity = 1.0
        } else {
            isReady = false
            
            let hours = Int(timeRemaining) / 3600
            let minutes = (Int(timeRemaining) % 3600) / 60
            let seconds = Int(timeRemaining) % 60
            
            timeRemainingText = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
            
            let underTwoHours = timeRemaining < (2 * 3600)
            if underTwoHours != isPulsing {
                isPulsing = underTwoHours
                if underTwoHours {
                    pulseOpacity = 1.05
                } else {
                    pulseOpacity = 1.0
                }
            }
        }
    }
}
