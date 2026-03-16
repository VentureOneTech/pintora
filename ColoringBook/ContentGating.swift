import Foundation

struct ContentGating {

    /// Number of free images per category (all categories have free images)
    static let freeImagesPerCategory = 5

    /// Check if a specific image is free
    static func isImageFree(category: String, imageName: String) -> Bool {
        guard let images = ImageLoader.categoryImages[category],
              let index = images.firstIndex(of: imageName) else {
            return false
        }
        return index < freeImagesPerCategory
    }

    /// No categories are fully locked anymore
    static func isCategoryFullyLocked(_ category: String) -> Bool {
        false
    }

    /// Number of free images in a category
    static func freeImageCount(for category: String) -> Int {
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
