import SwiftUI

struct PromptInputSheet: View {
    @EnvironmentObject var creationsManager: UserCreationsManager
    @EnvironmentObject var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss

    @State private var promptText = ""
    @State private var generatedImage: UIImage?
    @State private var errorMessage: String?
    @State private var showError = false

    @FocusState private var isTextFieldFocused: Bool

    private let accentColor = Color(red: 0.95, green: 0.6, blue: 0.2)
    private let bgColor = Color(red: 0.08, green: 0.07, blue: 0.18)

    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            Capsule()
                .fill(.white.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 14)
                .padding(.bottom, 16)

            if let generatedImage {
                // Preview state
                previewState(image: generatedImage)
            } else if creationsManager.isGenerating {
                // Generating state
                generatingState
            } else {
                // Input state
                inputState
            }
        }
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                bgColor

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accentColor.opacity(0.2), .clear],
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
        .modifier(PromptSheetModifier())
        .alert("Generation Failed", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text(errorMessage ?? "Something went wrong. Please try again.")
        }
    }

    // MARK: - Input State

    private var inputState: some View {
        VStack(spacing: 20) {
            // Icon
            Image(systemName: "wand.and.stars")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [accentColor, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Describe Your Page")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            // Text field
            TextField("", text: $promptText, prompt:
                Text("e.g., A majestic dragon in a garden")
                    .foregroundColor(.white.opacity(0.3))
            )
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .foregroundStyle(.white)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(.white.opacity(0.15), lineWidth: 0.5)
            )
            .padding(.horizontal, 24)
            .focused($isTextFieldFocused)
            .submitLabel(.done)
            .onSubmit {
                isTextFieldFocused = false
            }

            Text("AI will create a coloring book page based on your description.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.4))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)

            // Generate button
            Button {
                isTextFieldFocused = false
                generateImage()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Generate")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: [accentColor, Color(red: 0.9, green: 0.4, blue: 0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .shadow(color: accentColor.opacity(0.5), radius: 16, y: 6)
            }
            .disabled(promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
            .padding(.horizontal, 30)
            .padding(.bottom, 20)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextFieldFocused = true
            }
        }
    }

    // MARK: - Generating State

    private var generatingState: some View {
        VStack(spacing: 20) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)
                .tint(accentColor)

            Text("Creating your coloring page...")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            Text("This may take 10-20 seconds")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.4))

            Text("\"\(promptText)\"")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
                .italic()
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)

            Spacer()
            Spacer()
        }
    }

    // MARK: - Preview State

    private func previewState(image: UIImage) -> some View {
        VStack(spacing: 16) {
            Text("Your Coloring Page")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
                .padding(.horizontal, 30)

            HStack(spacing: 14) {
                // Try Again
                Button {
                    generatedImage = nil
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Try Again")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.2), lineWidth: 0.5)
                    )
                }

                // Save
                Button {
                    saveCreation()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Save")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(
                        LinearGradient(
                            colors: [.green.opacity(0.8), .green.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: .green.opacity(0.4), radius: 10, y: 4)
                }
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Actions

    private func generateImage() {
        Task {
            do {
                try await creationsManager.generatePreview(description: promptText)
                if let preview = creationsManager.previewImage {
                    generatedImage = preview
                }
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    private func saveCreation() {
        Task {
            do {
                try await creationsManager.savePreview(description: promptText, isUnlocked: purchaseManager.isUnlocked)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

// MARK: - Sheet Modifier

struct PromptSheetModifier: ViewModifier {
    private let bgColor = Color(red: 0.08, green: 0.07, blue: 0.18)

    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .presentationBackground(bgColor)
                .presentationCornerRadius(24)
        } else {
            content
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
    }
}
