import Foundation
import UIKit

struct UserCreation: Codable, Identifiable {
    let id: UUID
    let prompt: String
    let createdAt: Date
    let filename: String
}

@MainActor
class UserCreationsManager: ObservableObject {
    @Published var creations: [UserCreation] = []
    @Published var isGenerating = false
    @Published var canCreate = true
    @Published var previewImage: UIImage?

    private let fileManager = FileManager.default
    private let metadataFile = "creations.json"
    private let lastCreationKey = "lastCreationDate"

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
            // Free users: 1 per day
            guard let lastDate = UserDefaults.standard.object(forKey: lastCreationKey) as? Date else {
                canCreate = true
                return
            }
            canCreate = !Calendar.current.isDateInToday(lastDate)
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

        // Only apply daily limit for free users
        if !isUnlocked {
            UserDefaults.standard.set(Date(), forKey: lastCreationKey)
            canCreate = false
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
