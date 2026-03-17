import Foundation
import UIKit
import Security

struct UserCreation: Codable, Identifiable {
    let id: UUID
    let prompt: String
    let createdAt: Date
    let filename: String
}

// MARK: - Keychain Helper

private enum KeychainHelper {
    private static let service = "com.diamand.coloringbook"

    static func getInt(key: String) -> Int {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8),
              let value = Int(string) else {
            return 0
        }
        return value
    }

    static func setInt(key: String, value: Int) {
        let data = String(value).data(using: .utf8)!

        // Try to update first
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        if status == errSecItemNotFound {
            // Add new item
            var newItem = query
            newItem[kSecValueData as String] = data
            SecItemAdd(newItem as CFDictionary, nil)
        }
    }
}

// MARK: - UserCreationsManager

@MainActor
class UserCreationsManager: ObservableObject {
    @Published var creations: [UserCreation] = []
    @Published var isGenerating = false
    @Published var canCreate = true
    @Published var previewImage: UIImage?

    private let fileManager = FileManager.default
    private let metadataFile = "creations.json"
    private static let generationsKeychainKey = "totalGenerations"
    private static let freeGenerationLimit = 3

    private var creationsDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("UserCreations", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    init() {
        loadCreations()
    }

    func loadCreations() {
        let metaURL = creationsDirectory.appendingPathComponent(metadataFile)
        guard let data = try? Data(contentsOf: metaURL),
              let decoded = try? JSONDecoder().decode([UserCreation].self, from: data) else {
            creations = []
            return
        }
        creations = decoded.sorted { $0.createdAt > $1.createdAt }
    }

    /// Update canCreate based on whether user is unlocked (paid) or free
    func updateLimit(isUnlocked: Bool) {
        if isUnlocked {
            canCreate = true
        } else {
            let total = KeychainHelper.getInt(key: Self.generationsKeychainKey)
            canCreate = total < Self.freeGenerationLimit
        }
    }

    /// Generate a preview image (does not save yet)
    func generatePreview(description: String) async throws {
        isGenerating = true
        previewImage = nil
        defer { isGenerating = false }

        let image = try await GeminiImageGenerator.generate(description: description)
        previewImage = image
    }

    /// Save the current preview image as a creation
    func savePreview(description: String, isUnlocked: Bool) async throws {
        guard let image = previewImage else {
            throw GeminiError.noImageData
        }

        let id = UUID()
        let filename = "creation_\(id.uuidString).png"
        let fileURL = creationsDirectory.appendingPathComponent(filename)

        guard let pngData = image.pngData() else {
            throw GeminiError.decodingFailed
        }
        try pngData.write(to: fileURL)

        let creation = UserCreation(
            id: id,
            prompt: description,
            createdAt: Date(),
            filename: filename
        )

        creations.insert(creation, at: 0)
        saveMetadata()

        // Track total generations for free users (persists across reinstalls)
        if !isUnlocked {
            let total = KeychainHelper.getInt(key: Self.generationsKeychainKey) + 1
            KeychainHelper.setInt(key: Self.generationsKeychainKey, value: total)
            canCreate = total < Self.freeGenerationLimit
        }

        previewImage = nil

        ReviewManager.requestReviewIfNeeded()
    }

    func deleteCreation(_ creation: UserCreation) {
        let fileURL = creationsDirectory.appendingPathComponent(creation.filename)
        try? fileManager.removeItem(at: fileURL)
        creations.removeAll { $0.id == creation.id }
        saveMetadata()
    }

    func loadImage(for creation: UserCreation) -> UIImage? {
        let fileURL = creationsDirectory.appendingPathComponent(creation.filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    private func saveMetadata() {
        let metaURL = creationsDirectory.appendingPathComponent(metadataFile)
        guard let data = try? JSONEncoder().encode(creations) else { return }
        try? data.write(to: metaURL)
    }
}
