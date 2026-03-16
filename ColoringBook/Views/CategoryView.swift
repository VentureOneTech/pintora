import SwiftUI

struct CategoryView: View {
    let category: String
    let images: [String]

    @Environment(\.dismiss) private var dismiss
    @State private var isSelecting = false
    @State private var selectedIndices: Set<Int> = []
    @State private var selectedDrawing: DrawingDestination?

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    private var accentColor: Color {
        switch category {
        case "florals": return Color(red: 1.0, green: 0.4, blue: 0.6)
        case "geometricals": return Color(red: 0.3, green: 0.6, blue: 1.0)
        case "mandalas": return Color(red: 0.7, green: 0.4, blue: 1.0)
        case "zentangles": return Color(red: 0.2, green: 0.8, blue: 0.8)
        case "animals": return Color(red: 1.0, green: 0.6, blue: 0.2)
        default: return .gray
        }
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
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, imageName in
                        GlassDrawingCard(
                            imageName: imageName,
                            isSelected: selectedIndices.contains(index),
                            isSelecting: isSelecting,
                            accentColor: accentColor
                        )
                        .onTapGesture {
                            handleTap(index: index, imageName: imageName)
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
            ImageDetailView(imageName: dest.imageName, category: dest.category)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isSelecting)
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
                Text(category.capitalized)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("\(images.count) drawings")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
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
                Text(selectedIndices.count == images.count ? "Deselect All" : "Select All")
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

    // MARK: - Actions

    private func handleTap(index: Int, imageName: String) {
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
        }
    }

    private func cancelSelection() {
        isSelecting = false
        selectedIndices.removeAll()
    }

    private func toggleSelectAll() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedIndices.count == images.count {
                selectedIndices.removeAll()
            } else {
                selectedIndices = Set(0..<images.count)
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
                // Selection overlay
                if isSelecting && isSelected {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(accentColor.opacity(0.2))
                }
            }
            .overlay(alignment: .topTrailing) {
                if isSelecting {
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
}
