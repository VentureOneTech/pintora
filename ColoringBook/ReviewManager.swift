import StoreKit
import UIKit

enum ReviewManager {
    private static let actionCountKey = "positiveActionCount"
    private static let lastReviewVersionKey = "lastReviewVersion"

    /// Call this after a positive action (saving or printing an image).
    /// Shows the review prompt after the 3rd action, and at most once per app version.
    static func requestReviewIfNeeded() {
        let count = UserDefaults.standard.integer(forKey: actionCountKey) + 1
        UserDefaults.standard.set(count, forKey: actionCountKey)

        // Only prompt at 3rd, 10th, 30th saves
        guard [3, 10, 30].contains(count) else { return }

        // Don't prompt again for the same app version
        let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let lastVersion = UserDefaults.standard.string(forKey: lastReviewVersionKey)
        guard lastVersion != currentVersion else { return }

        UserDefaults.standard.set(currentVersion, forKey: lastReviewVersionKey)

        // Request review after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first {
                SKStoreReviewController.requestReview(in: scene)
            }
        }
    }
}
