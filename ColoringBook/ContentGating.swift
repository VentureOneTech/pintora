import Foundation

struct ContentGating {

    /// Categories where ALL images are locked (fully premium)
    static let fullyLockedCategories: Set<String> = [
        "sacred_geometry",
        "art_nouveau",
        "famous_faces",
        "celtic_knots",
        "architecture",
    ]

    /// Number of free images per category (for categories not fully locked)
    static let freeImagesPerCategory = 5

    /// Check if a specific image is free
    static func isImageFree(category: String, imageName: String) -> Bool {
        if fullyLockedCategories.contains(category) {
            return false
        }
        guard let images = ImageLoader.categoryImages[category],
              let index = images.firstIndex(of: imageName) else {
            return false
        }
        return index < freeImagesPerCategory
    }

    /// Check if a category is fully locked (all images premium)
    static func isCategoryFullyLocked(_ category: String) -> Bool {
        fullyLockedCategories.contains(category)
    }

    /// Number of free images in a category
    static func freeImageCount(for category: String) -> Int {
        if fullyLockedCategories.contains(category) {
            return 0
        }
        let total = ImageLoader.categoryImages[category]?.count ?? 0
        return min(freeImagesPerCategory, total)
    }

    /// Total number of images across all categories
    static func totalImageCount() -> Int {
        ImageLoader.categoryImages.values.reduce(0) { $0 + $1.count }
    }

    /// Total number of free images across all categories
    static func totalFreeImageCount() -> Int {
        ImageLoader.categories.reduce(0) { $0 + freeImageCount(for: $1) }
    }
}
