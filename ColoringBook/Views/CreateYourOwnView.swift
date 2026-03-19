import SwiftUI
import Photos

struct CreateYourOwnView: View {
    @EnvironmentObject var creationsManager: UserCreationsManager
    @EnvironmentObject var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss

    @State private var showPromptSheet = false
    @State private var showPaywall = false
    @State private var selectedCreationIndex: Int?
    @State private var creationToDelete: UserCreation?
    @State private var showDeleteConfirm = false

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var columns: [GridItem] {
        if sizeClass == .regular {
            return [GridItem(.adaptive(minimum: 250, maximum: 350), spacing: 18)]
        } else {
            return [GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 14)]
        }
    }

    private let accentColor = Color(red: 0.95, green: 0.6, blue: 0.2)

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 8)
                .padding(.bottom, 12)

            if creationsManager.creations.isEmpty {
                emptyState
            } else {
                creationsGrid
            }
        }
        .background {
            ZStack {
                Color(red: 0.06, green: 0.05, blue: 0.15)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accentColor.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 250
                        )
                    )
                    .frame(width: 500, height: 500)
                    .offset(y: -200)
                    .blur(radius: 60)
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showPromptSheet) {
            creationsManager.updateLimit(isUnlocked: purchaseManager.isUnlocked)
        } content: {
            PromptInputSheet()
                .environmentObject(creationsManager)
                .environmentObject(purchaseManager)
        }
        .onAppear {
            creationsManager.updateLimit(isUnlocked: purchaseManager.isUnlocked)
        }
        .fullScreenCover(isPresented: Binding(
            get: { selectedCreationIndex != nil },
            set: { if !$0 { selectedCreationIndex = nil } }
        )) {
            if let index = selectedCreationIndex {
                CreationDetailView(startIndex: index)
                    .environmentObject(creationsManager)
            }
        }
        .alert("Delete Creation?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let creation = creationToDelete {
                    withAnimation {
                        creationsManager.deleteCreation(creation)
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove this coloring page.")
        }
        .sheet(isPresented: $showPaywall) {
            creationsManager.updateLimit(isUnlocked: purchaseManager.isUnlocked)
        } content: {
            PaywallSheet()
                .environmentObject(purchaseManager)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(.ultraThinMaterial.opacity(0.6))
                    .clipShape(Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text("Create Your Own")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(limitText)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            Button {
                if creationsManager.canCreate {
                    showPromptSheet = true
                } else {
                    showPaywall = true
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(accentColor.opacity(0.8))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
    }

    private var limitText: String {
        if purchaseManager.isUnlocked {
            return "Unlimited creations"
        } else if creationsManager.canCreate {
            return "Free creations available"
        } else {
            return "Unlock for unlimited creations"
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "wand.and.stars")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [accentColor, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Create Your First Page")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Describe any scene and AI will generate\na unique coloring page just for you.")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)

            Button {
                if creationsManager.canCreate {
                    showPromptSheet = true
                } else {
                    showPaywall = true
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Create Now")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(width: 220, height: 52)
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
            .padding(.top, 8)

            Spacer()
            Spacer()
        }
    }

    // MARK: - Creations Grid

    private var creationsGrid: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(Array(creationsManager.creations.enumerated()), id: \.element.id) { index, creation in
                    CreationCard(creation: creation, accentColor: accentColor)
                        .onTapGesture {
                            selectedCreationIndex = index
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                creationToDelete = creation
                                showDeleteConfirm = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
    }
}

// MARK: - Creation Card

struct CreationCard: View {
    let creation: UserCreation
    let accentColor: Color

    @EnvironmentObject var creationsManager: UserCreationsManager
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
                    .aspectRatio(3.0 / 4.0, contentMode: .fit)
                    .overlay {
                        ProgressView()
                            .tint(.white.opacity(0.5))
                    }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.1), lineWidth: 0.5)
        )
        .overlay(alignment: .bottom) {
            Text(creation.prompt)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.6))
                .clipShape(
                    UnevenRoundedRectangle(
                        bottomLeadingRadius: 16,
                        bottomTrailingRadius: 16,
                        style: .continuous
                    )
                )
        }
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        .task {
            image = creationsManager.loadImage(for: creation)
        }
    }
}

// MARK: - Creation Detail View (print/save/delete + swipe)

struct CreationDetailView: View {
    let startIndex: Int

    @EnvironmentObject var creationsManager: UserCreationsManager
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int
    @State private var image: UIImage?
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var savedSuccessfully = false
    @State private var showDeleteConfirm = false
    @State private var dragOffset: CGFloat = 0

    private let accentColor = Color(red: 0.95, green: 0.6, blue: 0.2)

    init(startIndex: Int) {
        self.startIndex = startIndex
        _currentIndex = State(initialValue: startIndex)
    }

    private var currentCreation: UserCreation? {
        guard currentIndex >= 0 && currentIndex < creationsManager.creations.count else { return nil }
        return creationsManager.creations[currentIndex]
    }

    private var canGoBack: Bool { currentIndex > 0 }
    private var canGoForward: Bool { currentIndex < creationsManager.creations.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(.ultraThinMaterial.opacity(0.6))
                        .clipShape(Circle())
                }

                Spacer()

                VStack(spacing: 1) {
                    Text(currentCreation?.prompt.prefix(20).uppercased() ?? "")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)

                    if creationsManager.creations.count > 1 {
                        Text("\(currentIndex + 1) / \(creationsManager.creations.count)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.35))
                    }
                }

                Spacer()

                // Delete button
                SmallIconButton(icon: "trash", color: .red.opacity(0.8)) {
                    showDeleteConfirm = true
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)

            // Image with swipe (screenshot protected)
            ZStack {
                SecureImageView(image: image)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.3), radius: 12, y: 6)

                if image == nil {
                    ProgressView()
                        .tint(.white.opacity(0.5))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 12)
            .offset(x: dragOffset)
            .gesture(swipeGesture)

            // Action buttons
            HStack(spacing: 16) {
                GlassActionButton(
                    icon: "printer.fill",
                    title: "Print",
                    color: accentColor
                ) {
                    printImage()
                }

                GlassActionButton(
                    icon: "square.and.arrow.down.fill",
                    title: "Save",
                    color: .green
                ) {
                    saveImage()
                }
            }
            .padding(.horizontal, 30)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .background {
            ZStack {
                Color(red: 0.06, green: 0.05, blue: 0.15)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accentColor.opacity(0.15), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 300
                        )
                    )
                    .frame(width: 600, height: 600)
                    .offset(y: 200)
                    .blur(radius: 40)
            }
            .ignoresSafeArea()
        }
        .overlay {
            if savedSuccessfully {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Saved to gallery!")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .alert("Delete Creation?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                deleteCurrentCreation()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove this coloring page.")
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK") {}
        } message: {
            Text(alertMessage)
        }
        .task {
            loadCurrentImage()
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: savedSuccessfully)
    }

    // MARK: - Swipe Gesture

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 30)
            .onChanged { value in
                let translation = value.translation.width
                if (translation > 0 && !canGoBack) || (translation < 0 && !canGoForward) {
                    dragOffset = translation * 0.3
                } else {
                    dragOffset = translation
                }
            }
            .onEnded { value in
                let threshold: CGFloat = 80
                let velocity = value.predictedEndTranslation.width

                if (value.translation.width > threshold || velocity > 300) && canGoBack {
                    navigateTo(currentIndex - 1, slideOut: UIScreen.main.bounds.width)
                } else if (value.translation.width < -threshold || velocity < -300) && canGoForward {
                    navigateTo(currentIndex + 1, slideOut: -UIScreen.main.bounds.width)
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        dragOffset = 0
                    }
                }
            }
    }

    private func navigateTo(_ index: Int, slideOut: CGFloat) {
        let goingLeft = slideOut < 0
        withAnimation(.easeIn(duration: 0.15)) {
            dragOffset = slideOut
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            currentIndex = index
            loadCurrentImage()
            dragOffset = goingLeft ? UIScreen.main.bounds.width : -UIScreen.main.bounds.width
            withAnimation(.easeOut(duration: 0.2)) {
                dragOffset = 0
            }
        }
    }

    private func loadCurrentImage() {
        guard let creation = currentCreation else { return }
        image = creationsManager.loadImage(for: creation)
    }

    private func deleteCurrentCreation() {
        guard let creation = currentCreation else { return }
        creationsManager.deleteCreation(creation)

        if creationsManager.creations.isEmpty {
            dismiss()
        } else if currentIndex >= creationsManager.creations.count {
            currentIndex = creationsManager.creations.count - 1
            loadCurrentImage()
        } else {
            loadCurrentImage()
        }
    }

    private func printImage() {
        guard let image, let creation = currentCreation else { return }
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo.printInfo()
        printInfo.outputType = .general
        printInfo.jobName = "Create Your Own - \(creation.prompt.prefix(20))"
        printController.printInfo = printInfo
        printController.printingItem = image
        printController.present(animated: true)
        ReviewManager.requestReviewIfNeeded()
    }

    private func saveImage() {
        guard let image else { return }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    alertTitle = "Permission Required"
                    alertMessage = "Please allow photo library access in Settings."
                    showAlert = true
                }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        savedSuccessfully = true
                        ReviewManager.requestReviewIfNeeded()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            savedSuccessfully = false
                        }
                    } else {
                        alertTitle = "Error"
                        alertMessage = error?.localizedDescription ?? "Failed to save image."
                        showAlert = true
                    }
                }
            }
        }
    }
}

extension UserCreation: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: UserCreation, rhs: UserCreation) -> Bool {
        lhs.id == rhs.id
    }
}
