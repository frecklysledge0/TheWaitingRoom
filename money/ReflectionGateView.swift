import SwiftUI
import SwiftData
import UIKit

struct ReflectionGateView: View {
    let item: WaitingItem
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentStep: Int = 1
    @State private var answer1: String = ""
    @State private var answer2: String = ""
    @State private var answer3: String = ""
    
    private let step2Options = ["Never", "1–2x/week", "3–4x/week", "Daily"]
    private let step3Options = ["Yes, directly", "Somewhat", "Honestly, no"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appNavy.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // PROGRESS BAR
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.appNavyLight)
                                .frame(height: 4)
                            
                            Rectangle()
                                .fill(Color.appAmber)
                                .frame(width: geometry.size.width * CGFloat(currentStep) / 4.0, height: 4)
                                .animation(.spring(response: 0.4), value: currentStep)
                        }
                    }
                    .frame(height: 4)
                    
                    Spacer()
                    
                    // CONTENT AREA
                    Group {
                        if currentStep == 1 {
                            step1View
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        } else if currentStep == 2 {
                            step2View
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        } else if currentStep == 3 {
                            step3View
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        } else if currentStep == 4 {
                            summaryView
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    .animation(.spring(response: 0.4), value: currentStep)
                    
                    Spacer()
                }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        if currentStep > 1 {
                            Button(action: {
                                withAnimation {
                                    currentStep -= 1
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                    Text("Back")
                                }
                                .font(Typography.bodyLarge)
                                .foregroundColor(.appCream)
                            }
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cancel") { dismiss() }
                            .font(Typography.bodyLarge)
                            .foregroundColor(.appCream)
                    }
                }
            }
        }
    }
    
    // MARK: - Step 1: Location
    private var step1View: some View {
        VStack(spacing: Spacing.xl) {
            Text("🏠")
                .font(.system(size: 80))
            
            Text("Where exactly will this live?")
                .font(Typography.displayMedium)
                .foregroundColor(.appCream)
                .multilineTextAlignment(.center)
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                TextEditor(text: $answer1)
                    .font(Typography.bodyLarge)
                    .padding(Spacing.sm)
                    .frame(height: 120)
                    .scrollContentBackground(.hidden)
                    .background(Color.appNavyMid)
                    .foregroundColor(.appCream)
                    .cornerRadius(CornerRadius.md)
                
                if answer1.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 {
                    Text("Be specific — vague answers don't count.")
                        .font(Typography.bodySmall)
                        .foregroundColor(.appCrimson)
                }
            }
            .padding(.horizontal, 32)
            
            Button("Next") {
                withAnimation { currentStep = 2 }
            }
            .buttonStyle(PressStyleButton(
                backgroundColor: answer1.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10 ? Color.appAmber : Color.appNavyLight,
                foregroundColor: answer1.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10 ? .appNavy : Color.appCream.opacity(0.5)
            ))
            .padding(.horizontal, 32)
            .disabled(answer1.trimmingCharacters(in: .whitespacesAndNewlines).count < 10)
        }
    }
    
    // MARK: - Step 2: Frequency
    private var step2View: some View {
        VStack(spacing: Spacing.xl) {
            Text("📅")
                .font(.system(size: 80))
            
            Text("How often will you actually use this?")
                .font(Typography.displayMedium)
                .foregroundColor(.appCream)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.lg)
            
            VStack(spacing: Spacing.md) {
                // 2x2 Grid using nested HStacks
                HStack(spacing: Spacing.md) {
                    pillOption(text: step2Options[0], selection: $answer2)
                    pillOption(text: step2Options[1], selection: $answer2)
                }
                HStack(spacing: Spacing.md) {
                    pillOption(text: step2Options[2], selection: $answer2)
                    pillOption(text: step2Options[3], selection: $answer2)
                }
            }
            .padding(.horizontal, 32)
            
            if answer2 == "Never" {
                Text("Items used 0 times become expensive regret. 💭")
                    .font(Typography.bodySmall)
                    .foregroundColor(.appCrimson)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button("Next") {
                withAnimation { currentStep = 3 }
            }
            .buttonStyle(PressStyleButton(
                backgroundColor: answer2.isEmpty ? Color.appNavyLight : Color.appAmber,
                foregroundColor: answer2.isEmpty ? Color.appCream.opacity(0.5) : .appNavy
            ))
            .padding(.horizontal, 32)
            .disabled(answer2.isEmpty)
        }
    }
    
    // MARK: - Step 3: Alignment
    private var step3View: some View {
        VStack(spacing: Spacing.xl) {
            Text("🎯")
                .font(.system(size: 80))
            
            Text("Does this align with your financial goals right now?")
                .font(Typography.displayMedium)
                .foregroundColor(.appCream)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.lg)
            
            VStack(spacing: Spacing.md) {
                ForEach(step3Options, id: \.self) { option in
                    pillOption(text: option, selection: $answer3, fullWidth: true)
                }
            }
            .padding(.horizontal, 32)
            
            if answer3 == "Honestly, no" {
                Text("That's worth sitting with. There's no rush.")
                    .font(Typography.bodySmall)
                    .foregroundColor(.appCrimson)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button("Review") {
                withAnimation { currentStep = 4 }
            }
            .buttonStyle(PressStyleButton(
                backgroundColor: answer3.isEmpty ? Color.appNavyLight : Color.appAmber,
                foregroundColor: answer3.isEmpty ? Color.appCream.opacity(0.5) : .appNavy
            ))
            .padding(.horizontal, 32)
            .disabled(answer3.isEmpty)
        }
    }
    
    // MARK: - Summary View
    private var summaryView: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                Text("Your Reflection")
                    .font(Typography.displayMedium)
                    .foregroundColor(.appCream)
                
                VStack(spacing: Spacing.md) {
                    summaryCard(emoji: "🏠", label: "Where it will live", answer: answer1)
                    summaryCard(emoji: "📅", label: "Expected usage", answer: answer2)
                    summaryCard(emoji: "🎯", label: "Goal alignment", answer: answer3)
                }
                .padding(.horizontal, Spacing.lg)
                
                VStack(spacing: Spacing.md) {
                    Button(action: confirmPurchase) {
                        Text("I'm Buying It")
                    }
                    .buttonStyle(PressStyleButton(
                        backgroundColor: Color.appAmber,
                        foregroundColor: .appNavy
                    ))
                    
                    Button(action: { dismiss() }) {
                        Text("Put It Back")
                    }
                    .buttonStyle(PressStyleButton(
                        backgroundColor: Color.appNavy,
                        foregroundColor: .appAmber,
                        stroke: Color.appAmber
                    ))
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.md)
            }
            .padding(.bottom, Spacing.xxl)
        }
    }
    
    // MARK: - Helpers
    
    private func pillOption(text: String, selection: Binding<String>, fullWidth: Bool = false) -> some View {
        Button(action: {
            selection.wrappedValue = text
        }) {
            Text(text)
                .font(Typography.bodyLarge)
                .frame(maxWidth: fullWidth ? .infinity : .infinity)
                .padding(.vertical, Spacing.md)
                .background(selection.wrappedValue == text ? Color.appNavyLight : Color.clear)
                .foregroundColor(.appCream)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.pill)
                        .stroke(selection.wrappedValue == text ? Color.appAmber : Color.appCream.opacity(0.3), lineWidth: 1)
                )
        }
    }
    
    private func summaryCard(emoji: String, label: String, answer: String) -> some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Text(emoji)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(label)
                    .font(Typography.bodySmall)
                    .foregroundColor(Color.appCream.opacity(0.6))
                
                Text(answer)
                    .font(Typography.bodyLarge)
                    .foregroundColor(.appCream)
            }
            Spacer()
        }
        .padding(Spacing.md)
        .appCardStyle()
    }
    
    private func confirmPurchase() {
        item.reflectionLocation = answer1
        item.reflectionFrequency = answer2
        item.reflectionAlignment = answer3
        item.reflectionAnsweredAt = Date()
        item.decisionMadeAt = Date()
        
        item.status = .approved
        
        NotificationManager.shared.cancelNotifications(for: item)
        NotificationManager.shared.scheduleRegretCheck(for: item)
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        dismiss()
    }
}
