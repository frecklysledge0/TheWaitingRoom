import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct AddItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var priceText: String = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var imageData: Data? = nil
    
    private var characterCount: Int {
        name.count
    }
    
    private var isValid: Bool {
        let price = Double(priceText) ?? 0
        return !name.trimmingCharacters(in: .whitespaces).isEmpty && characterCount <= 60 && price > 0
    }
    
    private var previewItem: WaitingItem {
        let item = WaitingItem(name: name.isEmpty ? "Item Name" : name, price: Double(priceText) ?? 0.0)
        item.imageData = imageData
        return item
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appNavy.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        
                        // FORM FIELDS
                        VStack(spacing: Spacing.lg) {
                            
                            // Item Name
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                TextField("", text: $name, prompt: Text("Item name").foregroundColor(Color.appCream.opacity(0.35)))
                                    .foregroundColor(.appCream)
                                    .font(Typography.bodyLarge)
                                    .padding(.vertical, Spacing.sm)
                                    .overlay(
                                        Rectangle()
                                            .frame(height: 1)
                                            .foregroundColor(.appCream),
                                        alignment: .bottom
                                    )
                                    .onChange(of: name) { _, newValue in
                                        if newValue.count > 60 {
                                            name = String(newValue.prefix(60))
                                        }
                                    }
                                
                                HStack {
                                    Spacer()
                                    Text("\(characterCount)/60")
                                        .font(Typography.bodySmall)
                                        .foregroundColor(characterCount == 60 ? .appCrimson : Color.appCream.opacity(0.5))
                                }
                            }
                            
                            // Price
                            HStack {
                                Text("₹")
                                    .font(Typography.bodyLarge)
                                    .foregroundColor(.appCream)
                                
                                TextField("", text: $priceText, prompt: Text("0.00").foregroundColor(Color.appCream.opacity(0.35)))
                                    .keyboardType(.decimalPad)
                                    .font(Typography.bodyLarge)
                                    .foregroundColor(.appCream)
                            }
                            .padding(14)
                            .background(Color.appNavyMid)
                            .cornerRadius(12)
                            
                            // Photo Picker
                            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                                if let imageData = imageData, let uiImage = UIImage(data: imageData) {
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 150, height: 150)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                        
                                        Button(action: {
                                            self.imageData = nil
                                            self.selectedItem = nil
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 24))
                                                .foregroundColor(.appCream)
                                                .background(Circle().fill(Color.appNavy))
                                        }
                                        .padding(8)
                                    }
                                } else {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appNavyMid)
                                        .frame(width: 150, height: 150)
                                        .overlay(
                                            VStack(spacing: Spacing.sm) {
                                                Image(systemName: "camera.fill")
                                                    .font(.system(size: 32))
                                                Text("Add Photo")
                                                    .font(Typography.bodySmall)
                                            }
                                            .foregroundColor(Color.appCream.opacity(0.5))
                                        )
                                }
                            }
                            .onChange(of: selectedItem) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                        imageData = data
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                        }
                        
                        // LIVE PREVIEW CARD
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Preview")
                                .font(Typography.displaySmall)
                                .foregroundColor(Color.appCream.opacity(0.7))
                            
                            WaitingItemCard(item: previewItem, onWon: {})
                                .disabled(true) // non-interactive
                        }
                        
                        Spacer(minLength: Spacing.xxl)
                        
                        // SUBMIT BUTTON
                        Button(action: submitForm) {
                            Text("Lock It In 🔒")
                                .font(Typography.displaySmall)
                                .foregroundColor(isValid ? .appNavy : Color.appCream.opacity(0.5))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.md)
                                .background(isValid ? Color.appAmber : Color.appNavyLight)
                                .cornerRadius(CornerRadius.pill)
                        }
                        .disabled(!isValid)
                    }
                    .padding(Spacing.lg)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Add to Waiting Room")
                        .font(Typography.displaySmall)
                        .foregroundColor(.appCream)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appCream)
                    }
                }
            }
        }
    }
    
    private func submitForm() {
        let price = Double(priceText) ?? 0.0
        let newItem = WaitingItem(name: name, price: price)
        newItem.imageData = imageData
        
        modelContext.insert(newItem)
        
        // Haptic Feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Schedule pulse check notifications
        NotificationManager.shared.scheduleNotifications(for: newItem)
        
        dismiss()
    }
}
