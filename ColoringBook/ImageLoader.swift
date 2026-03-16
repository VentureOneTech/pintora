import SwiftUI
import UIKit

struct ImageLoader {

    /// All categories and their images
    static let categories = ["florals", "geometricals", "mandalas", "zentangles", "animals"]

    static let categoryImages: [String: [String]] = [
        "florals": ["acp_006", "acp_011", "acp_018", "acp_019", "acp_020", "acp_022", "acp_023", "acp_024", "acp_025", "acp_026", "acp_029"],
        "geometricals": ["acp_001", "acp_002", "acp_003", "acp_004", "acp_005", "acp_008", "acp_028"],
        "mandalas": ["acp_031", "acp_032", "acp_033", "acp_034", "acp_035", "acp_036", "acp_037", "acp_038", "acp_039", "acp_040", "acp_041", "acp_042"],
        "zentangles": ["acp_007", "acp_009", "acp_010", "acp_012", "acp_021", "acp_027", "acp_047", "acp_048", "acp_049", "acp_050"],
        "animals": ["acp_013", "acp_014", "acp_015", "acp_016", "acp_017", "acp_030", "acp_043", "acp_044", "acp_045", "acp_046"]
    ]

    /// Load a JPG image from the bundle
    static func loadImage(named name: String) -> UIImage? {
        let cleanName = name.replacingOccurrences(of: ".jpg", with: "")

        // Try from Resources/Imagens directory
        if let path = Bundle.main.path(forResource: cleanName, ofType: "jpg", inDirectory: "Resources/Imagens") {
            return UIImage(contentsOfFile: path)
        }
        // Try without directory
        if let path = Bundle.main.path(forResource: cleanName, ofType: "jpg") {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    /// Load a PDF as a UIImage from the bundle
    static func loadPDF(named name: String) -> UIImage? {
        let cleanName = name.replacingOccurrences(of: ".pdf", with: "")

        guard let path = Bundle.main.path(forResource: cleanName, ofType: "pdf")
                ?? Bundle.main.path(forResource: cleanName, ofType: "pdf", inDirectory: "Resources/Capas"),
              let pdf = CGPDFDocument(URL(fileURLWithPath: path) as CFURL),
              let page = pdf.page(at: 1) else {
            return nil
        }

        let pageRect = page.getBoxRect(.mediaBox)
        let renderer = UIGraphicsImageRenderer(size: pageRect.size)

        return renderer.image { ctx in
            ctx.cgContext.translateBy(x: 0, y: pageRect.size.height)
            ctx.cgContext.scaleBy(x: 1.0, y: -1.0)
            ctx.cgContext.drawPDFPage(page)
        }
    }

    /// Load the cover image for a category (uses the first image of the category)
    static func loadCover(for category: String) -> UIImage? {
        guard let firstImage = categoryImages[category]?.first else { return nil }
        return loadDrawing(named: firstImage)
    }

    /// Load the display image for a drawing (tries vitrine first, then regular)
    static func loadDrawing(named name: String) -> UIImage? {
        if let image = loadImage(named: "\(name)_vitrine") {
            return image
        }
        if let image = loadImage(named: name) {
            return image
        }
        if let image = loadPDF(named: name) {
            return image
        }
        return nil
    }
}
