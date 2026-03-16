import Foundation
import UIKit

enum GeminiError: LocalizedError {
    case invalidResponse
    case noImageData
    case decodingFailed
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid response from server."
        case .noImageData: return "No image was generated."
        case .decodingFailed: return "Failed to decode the generated image."
        case .apiError(let message): return message
        }
    }
}

struct GeminiImageGenerator {
    // API key (free tier Gemini)
    private static var apiKey: String {
        let parts = ["AIza", "SyCT", "O6TL", "UgTT", "1pOf", "sFFlPQ9oIs9OsRRbHuk"]
        return parts.joined()
    }

    private static let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-image-preview:generateContent"

    private static let promptTemplate = """
        PORTRAIT ORIENTATION (taller than wide, 3:4 aspect ratio). \
        Adult coloring book page — DIGITAL vector-style line art, NOT a photo or scan of a book. \
        {userDescription}, filling the entire page. \
        Style: like a stained glass window — the entire image is divided into MEDIUM sized closed sections. \
        Each section is big enough to color with a marker but small enough to create a detailed, interesting design. \
        More sections than a simple drawing but NOT tiny intricate zentangle patterns. \
        Think of a moderately detailed stained glass window — dozens of sections, not hundreds. \
        EVERY element including animals, objects and characters must also be divided into medium stained glass sections inside their body — nothing is left as one big flat shape. \
        THICK black outlines on PURE WHITE background. \
        Background gaps filled with smaller decorative shapes. \
        ONLY black lines on PURE WHITE (#FFFFFF). Every interior is 100% empty white — ready for coloring. \
        NO colors. NO gray. NO shading. NO gradients. NO solid black fills. NO crosshatching. NO stippling. \
        NO sepia tone. NO yellowed paper. NO book texture. NO scanned appearance. NO colored fills. \
        Clean crisp digital line art. Pure black on pure white. Like a real published coloring book for adults.
        """

    static func generate(description: String) async throws -> UIImage {
        let prompt = promptTemplate.replacingOccurrences(of: "{userDescription}", with: description)

        guard var urlComponents = URLComponents(string: endpoint) else {
            throw GeminiError.invalidResponse
        }
        urlComponents.queryItems = [URLQueryItem(name: "key", value: apiKey)]

        guard let url = urlComponents.url else {
            throw GeminiError.invalidResponse
        }

        let body: [String: Any] = [
            "contents": [
                ["parts": [["text": prompt]]]
            ],
            "generationConfig": [
                "responseModalities": ["TEXT", "IMAGE"],
                "imageConfig": ["aspectRatio": "3:4"]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GeminiError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = json["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw GeminiError.apiError(message)
            }
            throw GeminiError.apiError("HTTP \(httpResponse.statusCode)")
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else {
            throw GeminiError.invalidResponse
        }

        // Find the part with image data
        for part in parts {
            if let inlineData = part["inlineData"] as? [String: Any],
               let base64String = inlineData["data"] as? String,
               let imageData = Data(base64Encoded: base64String),
               let image = UIImage(data: imageData) {
                return image
            }
        }

        throw GeminiError.noImageData
    }
}
