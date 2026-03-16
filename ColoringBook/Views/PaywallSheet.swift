import SwiftUI

struct PaywallSheet: View {
    @EnvironmentObject var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss

    @State private var animateIcon = false

    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            Capsule()
                .fill(.white.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 14)
                .padding(.bottom, 20)

            // Lock icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.7, green: 0.4, blue: 1.0).opacity(0.4),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 50
                        )
                    )
                    .frame(width: 100, height: 100)

                Image(systemName: "lock.open.fill")
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.7, green: 0.5, blue: 1.0),
                                Color(red: 0.4, green: 0.6, blue: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(animateIcon ? 1.05 : 0.95)
                    .animation(
                        .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                        value: animateIcon
                    )
            }
            .padding(.bottom, 16)

            // Title
            Text("Unlock All Images")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.bottom, 6)

            // Subtitle
            Text("\(ContentGating.totalImageCount())+ coloring pages")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.bottom, 22)

            // Benefits
            VStack(alignment: .leading, spacing: 12) {
                benefitRow(icon: "paintpalette.fill", text: "All categories unlocked", color: .pink)
                benefitRow(icon: "wand.and.stars", text: "Unlimited AI-generated images", color: .orange)
                benefitRow(icon: "printer.fill", text: "Print any image", color: .blue)
                benefitRow(icon: "square.and.arrow.down.fill", text: "Save to gallery", color: .green)
                benefitRow(icon: "infinity", text: "One-time purchase, forever", color: .purple)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 24)

            // Purchase button
            Button {
                Task {
                    await purchaseManager.purchase()
                    if purchaseManager.isUnlocked {
                        dismiss()
                    }
                }
            } label: {
                HStack(spacing: 10) {
                    if purchaseManager.isPurchasing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Unlock for \(purchaseManager.displayPrice)")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.6, green: 0.3, blue: 1.0),
                            Color(red: 0.4, green: 0.4, blue: 1.0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .shadow(color: Color(red: 0.5, green: 0.3, blue: 1.0).opacity(0.5), radius: 16, y: 6)
            }
            .disabled(purchaseManager.isPurchasing)
            .padding(.horizontal, 30)
            .padding(.bottom, 14)

            // Restore
            Button {
                Task {
                    await purchaseManager.restorePurchases()
                    if purchaseManager.isUnlocked {
                        dismiss()
                    }
                }
            } label: {
                Text("Restore Purchase")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                Color(red: 0.08, green: 0.07, blue: 0.18)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.purple.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(y: -50)
                    .blur(radius: 60)
            }
            .ignoresSafeArea()
        )
        .modifier(PaywallSheetModifier())
        .onAppear {
            animateIcon = true
        }
    }

    private func benefitRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 32, height: 32)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(text)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

// MARK: - Paywall Sheet Styling Modifier

struct PaywallSheetModifier: ViewModifier {
    private let bgColor = Color(red: 0.08, green: 0.07, blue: 0.18)

    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content
                .presentationDetents([.height(560)])
                .presentationDragIndicator(.hidden)
                .presentationBackground(bgColor)
                .presentationCornerRadius(24)
        } else {
            content
                .presentationDetents([.height(560)])
                .presentationDragIndicator(.hidden)
        }
    }
}
