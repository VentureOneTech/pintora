import SwiftUI
import Photos

struct ImageDetailView: View {
    let images: [String]
    let category: String
    let startIndex: Int

    @EnvironmentObject var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int
    @State private var image: UIImage?
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var savedSuccessfully = false
    @State private var showPaywall = false
    @State private var dragOffset: CGFloat = 0

    enum SlideDirection {
        case left, right
    }

    init(images: [String], category: String, startIndex: Int) {
        self.images = images
        self.category = category
        self.startIndex = startIndex
        _currentIndex = State(initialValue: startIndex)
    }

    private var currentImageName: String {
        images[currentIndex]
    }

    private var accentColor: Color {
        ImageLoader.metadata(for: category)?.accentColor ?? .gray
    }

    private var isFree: Bool {
        purchaseManager.isUnlocked || ContentGating.isImageFree(category: category, imageName: currentImageName)
    }

    private var canGoBack: Bool { currentIndex > 0 }
    private var canGoForward: Bool { currentIndex < images.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            topBar
                .padding(.top, 8)
                .padding(.bottom, 8)

            // Image with swipe (screenshot protected)
            ZStack {
                SecureImageView(image: image)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.3), radius: 12, y: 6)

                // Lock overlay centered for locked images
                if !isFree {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.black.opacity(0.08))
                        .overlay {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 48, weight: .medium))
                                .foregroundStyle(.white.opacity(0.8))
                                .padding(24)
                                .background(.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                        .onTapGesture {
                            showPaywall = true
                        }
                }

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
            if isFree {
                actionButtons
                    .padding(.top, 12)
                    .padding(.bottom, 16)
            } else {
                lockedActionBar
                    .padding(.top, 12)
                    .padding(.bottom, 16)
            }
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
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK") {}
        } message: {
            Text(alertMessage)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallSheet()
                .environmentObject(purchaseManager)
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
                // Only allow horizontal drag when not at bounds
                let translation = value.translation.width
                if (translation > 0 && !canGoBack) || (translation < 0 && !canGoForward) {
                    dragOffset = translation * 0.3 // Rubber band effect
                } else {
                    dragOffset = translation
                }
            }
            .onEnded { value in
                let threshold: CGFloat = 80
                let velocity = value.predictedEndTranslation.width

                if (value.translation.width > threshold || velocity > 300) && canGoBack {
                    navigateTo(currentIndex - 1, direction: .right)
                } else if (value.translation.width < -threshold || velocity < -300) && canGoForward {
                    navigateTo(currentIndex + 1, direction: .left)
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        dragOffset = 0
                    }
                }
            }
    }

    private func navigateTo(_ index: Int, direction: SlideDirection) {
        let slideOut: CGFloat = direction == .left ? -UIScreen.main.bounds.width : UIScreen.main.bounds.width
        withAnimation(.easeIn(duration: 0.15)) {
            dragOffset = slideOut
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            currentIndex = index
            image = ImageLoader.loadDrawing(named: images[index])
            dragOffset = direction == .left ? UIScreen.main.bounds.width : -UIScreen.main.bounds.width
            withAnimation(.easeOut(duration: 0.2)) {
                dragOffset = 0
            }
        }
    }

    private func loadCurrentImage() {
        image = ImageLoader.loadDrawing(named: currentImageName)
    }

    // MARK: - Top Bar

    private var topBar: some View {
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
                Text(currentImageName.uppercased())
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.6))

                Text("\(currentIndex + 1) / \(images.count)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.35))
            }

            Spacer()

            // Placeholder for balance
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Action Buttons (Free)

    private var actionButtons: some View {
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
    }

    // MARK: - Locked Action Bar

    private var lockedActionBar: some View {
        Button {
            showPaywall = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text("Unlock to Print & Save")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.6, green: 0.3, blue: 1.0),
                                    Color(red: 0.4, green: 0.4, blue: 1.0)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            ).opacity(0.5)
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.3), .white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.5
                    )
            )
            .shadow(color: Color.purple.opacity(0.4), radius: 12, x: 0, y: 6)
        }
        .padding(.horizontal, 30)
    }

    // MARK: - Actions

    private func printImage() {
        guard let image else { return }
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo.printInfo()
        printInfo.outputType = .general
        printInfo.jobName = "\(category) - \(currentImageName)"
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

// MARK: - Glass Action Button

struct GlassActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))

                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(.ultraThinMaterial)

                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(color.opacity(0.3))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.3), .white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.5
                    )
            )
            .shadow(color: color.opacity(0.4), radius: 12, x: 0, y: 6)
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// MARK: - Small Icon Button (for delete, etc.)

struct SmallIconButton: View {
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
                .padding(10)
                .background(.ultraThinMaterial.opacity(0.6))
                .clipShape(Circle())
        }
    }
}

// MARK: - Zoomable Image (UIKit wrapper)

struct ZoomableImageView: UIViewRepresentable {
    let image: UIImage?

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 5.0
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .clear
        scrollView.bouncesZoom = true

        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .clear
        imageView.tag = 100
        scrollView.addSubview(imageView)

        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
        context.coordinator.scrollView = scrollView

        return scrollView
    }

    func updateUIView(_ scrollView: UIScrollView, context: Context) {
        guard let imageView = scrollView.viewWithTag(100) as? UIImageView else { return }
        imageView.image = image
        imageView.frame = scrollView.bounds
        scrollView.contentSize = scrollView.bounds.size
        scrollView.zoomScale = 1.0
        context.coordinator.scrollView = scrollView
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject, UIScrollViewDelegate {
        weak var scrollView: UIScrollView?

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            scrollView.viewWithTag(100)
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView else { return }
            if scrollView.zoomScale > 1.0 {
                scrollView.setZoomScale(1.0, animated: true)
            } else {
                let location = gesture.location(in: scrollView.viewWithTag(100))
                let zoomRect = CGRect(
                    x: location.x - 50,
                    y: location.y - 50,
                    width: 100,
                    height: 100
                )
                scrollView.zoom(to: zoomRect, animated: true)
            }
        }
    }
}

#Preview {
    ImageDetailView(images: ["animals_0001"], category: "animals", startIndex: 0)
        .environmentObject(PurchaseManager())
}
