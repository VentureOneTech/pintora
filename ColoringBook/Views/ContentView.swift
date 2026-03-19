import SwiftUI

// MARK: - Animated Mesh Background

struct MeshBackground: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.07, blue: 0.18),
                    Color(red: 0.12, green: 0.08, blue: 0.25),
                    Color(red: 0.06, green: 0.05, blue: 0.15)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Floating orbs
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.purple.opacity(0.5), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .offset(x: animate ? 50 : -50, y: animate ? -100 : -200)
                .blur(radius: 60)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.blue.opacity(0.4), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 180
                    )
                )
                .frame(width: 350, height: 350)
                .offset(x: animate ? -80 : 80, y: animate ? 200 : 100)
                .blur(radius: 50)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.pink.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 150
                    )
                )
                .frame(width: 300, height: 300)
                .offset(x: animate ? 120 : -30, y: animate ? -30 : 150)
                .blur(radius: 40)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Content View

struct ContentView: View {
    @EnvironmentObject var purchaseManager: PurchaseManager
    @EnvironmentObject var creationsManager: UserCreationsManager
    @State private var selectedCategory: String?
    @State private var showPaywall = false
    @State private var showCreateYourOwn = false

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var columns: [GridItem] {
        if sizeClass == .regular {
            // iPad: bigger cards, 2 per row
            return [GridItem(.adaptive(minimum: 300, maximum: 500), spacing: 20)]
        } else {
            // iPhone: original layout
            return [GridItem(.adaptive(minimum: 160, maximum: 220), spacing: 16)]
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.top, 20)
                        .padding(.bottom, 16)

                    // Create Your Own card
                    CreateYourOwnCard {
                        showCreateYourOwn = true
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)

                    // Categories grid
                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(ImageLoader.categories, id: \.self) { category in
                            GlassCategoryCard(
                                category: category,
                                isUnlocked: purchaseManager.isUnlocked
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .background {
                MeshBackground()
                    .ignoresSafeArea()
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $selectedCategory) { category in
                CategoryView(
                    category: category,
                    images: ImageLoader.categoryImages[category] ?? []
                )
                .environmentObject(purchaseManager)
            }
            .fullScreenCover(isPresented: $showCreateYourOwn) {
                CreateYourOwnView()
                    .environmentObject(creationsManager)
                    .environmentObject(purchaseManager)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallSheet()
                    .environmentObject(purchaseManager)
            }
        }
    }

    private var headerView: some View {
        ZStack {
            // Logo centered
            if let logoImage = UIImage(named: "pintora_logo") ?? UIImage(contentsOfFile: Bundle.main.path(forResource: "pintora_logo", ofType: "png") ?? "") {
                Image(uiImage: logoImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 32)
            }

            // Crown button on the right
            if !purchaseManager.isUnlocked {
                HStack {
                    Spacer()
                    Button {
                        showPaywall = true
                    } label: {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(10)
                            .background(.ultraThinMaterial.opacity(0.6))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

// MARK: - Extension to make String identifiable for fullScreenCover

extension String: @retroactive Identifiable {
    public var id: String { self }
}

// MARK: - Glass Category Card

struct GlassCategoryCard: View {
    let category: String
    let isUnlocked: Bool
    let action: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var coverImage: UIImage?

    private var imageHeight: CGFloat {
        sizeClass == .regular ? 260 : 150
    }

    private var meta: CategoryMetadata? {
        ImageLoader.metadata(for: category)
    }

    private var imageCount: Int {
        ImageLoader.categoryImages[category]?.count ?? 0
    }

    private var accentColor: Color {
        meta?.accentColor ?? .gray
    }

    private var categoryIcon: String {
        meta?.icon ?? "paintbrush.fill"
    }

    private var isFullyLocked: Bool {
        !isUnlocked && ContentGating.isCategoryFullyLocked(category)
    }

    private var freeCount: Int {
        ContentGating.freeImageCount(for: category)
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // Image area
                ZStack {
                    if let coverImage {
                        Image(uiImage: coverImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: imageHeight)
                            .clipped()
                    } else {
                        accentColor.opacity(0.3)
                            .frame(height: imageHeight)
                            .overlay {
                                Image(systemName: categoryIcon)
                                    .font(.system(size: 40))
                                    .foregroundStyle(accentColor.opacity(0.6))
                            }
                    }

                    // Gradient overlay at bottom of image
                    VStack {
                        Spacer()
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 60)
                    }

                    // Lock badge for fully locked categories
                    if isFullyLocked {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(7)
                                    .background(.black.opacity(0.5))
                                    .clipShape(Circle())
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                    // "X free" badge for partially free categories
                    else if !isUnlocked && freeCount > 0 && freeCount < imageCount {
                        VStack {
                            HStack {
                                Spacer()
                                Text("\(freeCount) free")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.black.opacity(0.5))
                                    .clipShape(Capsule())
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(height: imageHeight)

                // Glass info bar
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meta?.displayName ?? category.capitalized)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("\(imageCount) drawings")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.6))
                    }

                    Spacer()

                    // Arrow icon
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(accentColor)
                        .padding(8)
                        .background(accentColor.opacity(0.2))
                        .clipShape(Circle())
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial.opacity(0.8))
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.3),
                                .white.opacity(0.05),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: accentColor.opacity(0.3), radius: 20, x: 0, y: 10)
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(CardPressStyle())
        .task {
            coverImage = ImageLoader.loadCover(for: category)
        }
    }
}

// MARK: - Card Press Button Style

struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Create Your Own Card

struct CreateYourOwnCard: View {
    let action: () -> Void

    @State private var animateGlow = false

    private let accentColor = Color(red: 0.95, green: 0.6, blue: 0.2)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accentColor.opacity(0.4), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                            )
                        )
                        .frame(width: 56, height: 56)

                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [accentColor, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(animateGlow ? 1.05 : 0.95)
                        .animation(
                            .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                            value: animateGlow
                        )
                }

                // Text
                VStack(alignment: .leading, spacing: 3) {
                    Text("Create Your Own")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("AI-generated coloring pages")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(accentColor)
                    .padding(10)
                    .background(accentColor.opacity(0.2))
                    .clipShape(Circle())
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [accentColor.opacity(0.4), .white.opacity(0.05), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: accentColor.opacity(0.3), radius: 20, x: 0, y: 10)
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(CardPressStyle())
        .onAppear {
            animateGlow = true
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(PurchaseManager())
        .environmentObject(UserCreationsManager())
}
