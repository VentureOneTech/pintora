import SwiftUI

struct CategoryView: View {
    let category: String
    let images: [String]

    @EnvironmentObject var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @State private var isSelecting = false
    @State private var selectedIndices: Set<Int> = []
    @State private var selectedDrawing: DrawingDestination?
    @State private var showPaywall = false
    @State private var imageViewCount = 0
    @State private var showUpgradeBanner = false
    @State private var bannerDismissed = false

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var columns: [GridItem] {
        if sizeClass == .regular {
            return [GridItem(.adaptive(minimum: 250, maximum: 350), spacing: 18)]
        } else {
            return [GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 14)]
        }
    }

    private var accentColor: Color {
        ImageLoader.metadata(for: category)?.accentColor ?? .gray
    }

    private var freeCount: Int {
        ContentGating.freeImageCount(for: category)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Custom navigation bar
            categoryHeader
                .padding(.top, 8)
                .padding(.bottom, 12)

            // Selection toolbar
            if isSelecting {
                selectionToolbar
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Images grid
            ScrollView(showsIndicators: false) {
                // Upgrade banner (after 3 image views, once per session, free users only)
                if showUpgradeBanner && !bannerDismissed && !purchaseManager.isUnlocked {
                    upgradeBanner
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, imageName in
                        let isFree = purchaseManager.isUnlocked || ContentGating.isImageFree(category: category, imageName: imageName)

                        GlassDrawingCard(
                            imageName: imageName,
                            isSelected: selectedIndices.contains(index),
                            isSelecting: isSelecting,
                            isLocked: !isFree,
                            accentColor: accentColor
                        )
                        .onTapGesture {
                            handleTap(index: index, imageName: imageName, isFree: isFree)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 30)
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
        .fullScreenCover(item: $selectedDrawing) { dest in
            ImageDetailView(
                images: images,
                category: dest.category,
                startIndex: images.firstIndex(of: dest.imageName) ?? 0
            )
            .environmentObject(purchaseManager)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallSheet()
                .environmentObject(purchaseManager)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isSelecting)
    }

    // MARK: - Upgrade Banner

    private var upgradeBanner: some View {
        Button {
            showPaywall = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text("Unlock all \(ContentGating.totalImageCount())+ images")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Plus unlimited AI creations")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        bannerDismissed = true
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(6)
                        .background(.white.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial.opacity(0.7))
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.6, green: 0.3, blue: 1.0).opacity(0.2),
                                    Color(red: 0.4, green: 0.4, blue: 1.0).opacity(0.1)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.2), .white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.5
                    )
            )
        }
    }

    // MARK: - Header

    private var categoryHeader: some View {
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
                Text(ImageLoader.metadata(for: category)?.displayName ?? category.capitalized)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                if purchaseManager.isUnlocked {
                    Text("\(images.count) drawings")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                } else {
                    Text("\(freeCount) of \(images.count) free")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }

            Spacer()

            Button {
                withAnimation {
                    if isSelecting {
                        cancelSelection()
                    } else {
                        isSelecting = true
                    }
                }
            } label: {
                Image(systemName: isSelecting ? "xmark" : "checkmark.circle")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(isSelecting ? .white : accentColor)
                    .padding(12)
                    .background(
                        isSelecting
                            ? AnyShapeStyle(.ultraThinMaterial.opacity(0.6))
                            : AnyShapeStyle(accentColor.opacity(0.2))
                    )
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Selection Toolbar

    private var selectionToolbar: some View {
        HStack(spacing: 12) {
            Button {
                toggleSelectAll()
            } label: {
                Text(selectedIndices.count == selectableCount ? "Deselect All" : "Select All")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial.opacity(0.5))
                    .clipShape(Capsule())
            }

            Spacer()

            if !selectedIndices.isEmpty {
                Button {
                    printSelected()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "printer.fill")
                            .font(.system(size: 13))
                        Text("Print (\(selectedIndices.count))")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(accentColor.gradient)
                    .clipShape(Capsule())
                    .shadow(color: accentColor.opacity(0.5), radius: 10, y: 4)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    // MARK: - Helpers

    /// Number of images that can be selected (only free ones, unless unlocked)
    private var selectableCount: Int {
        if purchaseManager.isUnlocked { return images.count }
        return images.enumerated().filter { index, name in
            ContentGating.isImageFree(category: category, imageName: name)
        }.count
    }

    private func isSelectableIndex(_ index: Int) -> Bool {
        if purchaseManager.isUnlocked { return true }
        return ContentGating.isImageFree(category: category, imageName: images[index])
    }

    // MARK: - Actions

    private func handleTap(index: Int, imageName: String, isFree: Bool) {
        if isSelecting && !isFree {
            // Can't select locked images
            return
        }

        if isSelecting {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                if selectedIndices.contains(index) {
                    selectedIndices.remove(index)
                } else {
                    selectedIndices.insert(index)
                }
            }
        } else {
            selectedDrawing = DrawingDestination(imageName: imageName, category: category)
            imageViewCount += 1
            if imageViewCount >= 3 && !bannerDismissed && !purchaseManager.isUnlocked {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    showUpgradeBanner = true
                }
            }
        }
    }

    private func cancelSelection() {
        isSelecting = false
        selectedIndices.removeAll()
    }

    private func toggleSelectAll() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedIndices.count == selectableCount {
                selectedIndices.removeAll()
            } else {
                // Only select free images
                selectedIndices = Set(
                    images.enumerated()
                        .filter { isSelectableIndex($0.offset) }
                        .map(\.offset)
                )
            }
        }
    }

    private func printSelected() {
        let imagesToPrint = selectedIndices.sorted().compactMap { index -> UIImage? in
            ImageLoader.loadDrawing(named: images[index])
        }
        guard !imagesToPrint.isEmpty else { return }

        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo.printInfo()
        printInfo.outputType = .general
        printInfo.jobName = "\(category) - \(selectedIndices.count) images"
        printController.printInfo = printInfo
        printController.printingItems = imagesToPrint
        printController.present(animated: true)
        ReviewManager.requestReviewIfNeeded()
    }
}

// MARK: - Drawing Destination

struct DrawingDestination: Hashable, Identifiable {
    let imageName: String
    let category: String
    var id: String { imageName }
}

// MARK: - Glass Drawing Card

struct GlassDrawingCard: View {
    let imageName: String
    var isSelected: Bool = false
    var isSelecting: Bool = false
    var isLocked: Bool = false
    var accentColor: Color = .blue

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
                    .aspectRatio(1.0, contentMode: .fit)
                    .overlay {
                        ProgressView()
                            .tint(.white.opacity(0.5))
                    }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            // Lock overlay for premium images (light so user can still see the image)
            if isLocked {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.black.opacity(0.05))
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(6)
                            .background(.black.opacity(0.4))
                            .clipShape(Circle())
                            .padding(8)
                    }
            }
            // Selection overlay
            else if isSelecting && isSelected {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(accentColor.opacity(0.2))
            }
        }
        .overlay(alignment: .topTrailing) {
            if isSelecting && !isLocked {
                ZStack {
                    Circle()
                        .fill(isSelected ? accentColor : .white.opacity(0.2))
                        .frame(width: 26, height: 26)

                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .padding(8)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    isSelected ? accentColor : .white.opacity(0.1),
                    lineWidth: isSelected ? 2.5 : 0.5
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        .scaleEffect(isSelected ? 0.96 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .task {
            image = ImageLoader.loadDrawing(named: imageName)
        }
    }
}

#Preview {
    CategoryView(category: "florals", images: ImageLoader.categoryImages["florals"] ?? [])
        .environmentObject(PurchaseManager())
}
