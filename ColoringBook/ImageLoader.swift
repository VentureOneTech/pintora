import SwiftUI
import UIKit

struct CategoryMetadata {
    let id: String
    let displayName: String
    let icon: String
    let accentColor: Color
}

struct ImageLoader {

    /// All category metadata (order determines display order)
    static let categoryMeta: [CategoryMetadata] = [
        CategoryMetadata(id: "animals", displayName: "Animals", icon: "pawprint.fill",
                         accentColor: Color(red: 1.0, green: 0.6, blue: 0.2)),
        CategoryMetadata(id: "flowers", displayName: "Flowers", icon: "leaf.fill",
                         accentColor: Color(red: 1.0, green: 0.4, blue: 0.6)),
        CategoryMetadata(id: "mandalas", displayName: "Mandalas", icon: "circle.hexagongrid.fill",
                         accentColor: Color(red: 0.7, green: 0.4, blue: 1.0)),
        CategoryMetadata(id: "geometric_patterns", displayName: "Geometric", icon: "hexagon.fill",
                         accentColor: Color(red: 0.3, green: 0.6, blue: 1.0)),
        CategoryMetadata(id: "fantasy", displayName: "Fantasy", icon: "sparkles",
                         accentColor: Color(red: 0.9, green: 0.5, blue: 1.0)),
        CategoryMetadata(id: "pets", displayName: "Pets", icon: "cat.fill",
                         accentColor: Color(red: 1.0, green: 0.75, blue: 0.3)),
        CategoryMetadata(id: "underwater", displayName: "Underwater", icon: "fish.fill",
                         accentColor: Color(red: 0.2, green: 0.7, blue: 0.9)),
        CategoryMetadata(id: "space", displayName: "Space", icon: "moon.stars.fill",
                         accentColor: Color(red: 0.4, green: 0.3, blue: 0.9)),
        CategoryMetadata(id: "art_nouveau", displayName: "Art Nouveau", icon: "paintpalette.fill",
                         accentColor: Color(red: 0.8, green: 0.6, blue: 0.3)),
        CategoryMetadata(id: "celtic_knots", displayName: "Celtic Knots", icon: "circle.grid.cross.fill",
                         accentColor: Color(red: 0.3, green: 0.7, blue: 0.5)),
        CategoryMetadata(id: "sacred_geometry", displayName: "Sacred Geometry", icon: "triangle.fill",
                         accentColor: Color(red: 0.6, green: 0.5, blue: 0.9)),
        CategoryMetadata(id: "paisley", displayName: "Paisley", icon: "drop.fill",
                         accentColor: Color(red: 0.8, green: 0.3, blue: 0.5)),
        CategoryMetadata(id: "architecture", displayName: "Architecture", icon: "building.columns.fill",
                         accentColor: Color(red: 0.5, green: 0.6, blue: 0.7)),
        CategoryMetadata(id: "famous_faces", displayName: "Famous Faces", icon: "person.crop.circle.fill",
                         accentColor: Color(red: 0.9, green: 0.4, blue: 0.4)),
        CategoryMetadata(id: "tech", displayName: "Tech", icon: "cpu.fill",
                         accentColor: Color(red: 0.2, green: 0.8, blue: 0.8)),
    ]

    /// Category IDs in display order
    static let categories: [String] = categoryMeta.map(\.id)

    /// Lookup metadata by category ID
    static func metadata(for category: String) -> CategoryMetadata? {
        categoryMeta.first { $0.id == category }
    }

    static let categoryImages: [String: [String]] = [
        "animals": ["animals_0001", "animals_0002", "animals_0003", "animals_0004", "animals_0005", "animals_0006", "animals_0007", "animals_0008", "animals_0009", "animals_0010", "animals_0011", "animals_0012", "animals_0013", "animals_0014", "animals_0015", "animals_0016", "animals_0017", "animals_0018", "animals_0019", "animals_0020", "animals_0021", "animals_0022", "animals_0023", "animals_0024", "animals_0025", "animals_0026", "animals_0027", "animals_0028", "animals_0029", "animals_0030", "animals_0031", "animals_0032", "animals_0033", "animals_0034", "animals_0035", "animals_0036", "animals_0037", "animals_0038", "animals_0039", "animals_0040", "animals_0041", "animals_0042", "animals_0043", "animals_0044", "animals_0045", "animals_0046", "animals_0047", "animals_0048", "animals_0049", "animals_0050", "animals_varied_0001", "animals_varied_0002", "animals_varied_0003"],
        "architecture": ["architecture_0001", "architecture_0002", "architecture_0003", "architecture_0004", "architecture_0005", "architecture_0006", "architecture_0007", "architecture_0008", "architecture_0009", "architecture_0010", "architecture_0011", "architecture_0012", "architecture_0013", "architecture_0014", "architecture_0015", "architecture_0016", "architecture_0017", "architecture_0018", "architecture_0019", "architecture_0020", "architecture_0021", "architecture_0022", "architecture_0023", "architecture_0024", "architecture_0025", "architecture_0026", "architecture_0027", "architecture_0028", "architecture_0029", "architecture_0030", "architecture_0031", "architecture_0032", "architecture_0033", "architecture_0034", "architecture_0035", "architecture_0036", "architecture_0037", "architecture_0038", "architecture_0039", "architecture_0040", "architecture_0041", "architecture_0042", "architecture_0043", "architecture_0044", "architecture_0045", "architecture_0046", "architecture_0047", "architecture_0048", "architecture_0049", "architecture_0050", "architecture_varied_0001", "architecture_varied_0002", "architecture_varied_0003"],
        "art_nouveau": ["art_nouveau_0001", "art_nouveau_0002", "art_nouveau_0003", "art_nouveau_0004", "art_nouveau_0005", "art_nouveau_0006", "art_nouveau_0007", "art_nouveau_0008", "art_nouveau_0009", "art_nouveau_0010", "art_nouveau_0011", "art_nouveau_0012", "art_nouveau_0013", "art_nouveau_0014", "art_nouveau_0015", "art_nouveau_0016", "art_nouveau_0017", "art_nouveau_0018", "art_nouveau_0019", "art_nouveau_0020", "art_nouveau_0021", "art_nouveau_0022", "art_nouveau_0023", "art_nouveau_0024", "art_nouveau_0025", "art_nouveau_0026", "art_nouveau_0027", "art_nouveau_0028", "art_nouveau_0029", "art_nouveau_0030", "art_nouveau_0031", "art_nouveau_0032", "art_nouveau_0033", "art_nouveau_0034", "art_nouveau_0035", "art_nouveau_0036", "art_nouveau_0037", "art_nouveau_0038", "art_nouveau_0039", "art_nouveau_0040", "art_nouveau_0041", "art_nouveau_0042", "art_nouveau_0043", "art_nouveau_0044", "art_nouveau_0045", "art_nouveau_0046", "art_nouveau_0047", "art_nouveau_0048", "art_nouveau_0049", "art_nouveau_0050", "art_nouveau_varied_0001", "art_nouveau_varied_0002", "art_nouveau_varied_0003"],
        "celtic_knots": ["celtic_knots_0001", "celtic_knots_0002", "celtic_knots_0003", "celtic_knots_0004", "celtic_knots_0005", "celtic_knots_0006", "celtic_knots_0007", "celtic_knots_0008", "celtic_knots_0009", "celtic_knots_0010", "celtic_knots_0011", "celtic_knots_0012", "celtic_knots_0013", "celtic_knots_0014", "celtic_knots_0015", "celtic_knots_0016", "celtic_knots_0017", "celtic_knots_0018", "celtic_knots_0019", "celtic_knots_0020", "celtic_knots_0021", "celtic_knots_0022", "celtic_knots_0023", "celtic_knots_0024", "celtic_knots_0025", "celtic_knots_0026", "celtic_knots_0027", "celtic_knots_0028", "celtic_knots_0029", "celtic_knots_0030", "celtic_knots_0031", "celtic_knots_0032", "celtic_knots_0033", "celtic_knots_0034", "celtic_knots_0035", "celtic_knots_0036", "celtic_knots_0037", "celtic_knots_0038", "celtic_knots_0039", "celtic_knots_0040", "celtic_knots_0041", "celtic_knots_0042", "celtic_knots_0043", "celtic_knots_0044", "celtic_knots_0045", "celtic_knots_0046", "celtic_knots_0047", "celtic_knots_0048", "celtic_knots_0049", "celtic_knots_0050", "celtic_knots_varied_0001", "celtic_knots_varied_0002", "celtic_knots_varied_0003"],
        "famous_faces": ["famous_faces_0001", "famous_faces_0002", "famous_faces_0003", "famous_faces_0004", "famous_faces_0005", "famous_faces_0006", "famous_faces_0007", "famous_faces_0008", "famous_faces_0009", "famous_faces_0010", "famous_faces_0011", "famous_faces_0012", "famous_faces_0013", "famous_faces_0014", "famous_faces_0015", "famous_faces_0016", "famous_faces_0017", "famous_faces_0018", "famous_faces_0019", "famous_faces_0020", "famous_faces_0021", "famous_faces_0022", "famous_faces_0023", "famous_faces_0024", "famous_faces_0025", "famous_faces_0026", "famous_faces_0027", "famous_faces_0028", "famous_faces_0029", "famous_faces_0030", "famous_faces_0031", "famous_faces_0032", "famous_faces_0033", "famous_faces_0034", "famous_faces_0035", "famous_faces_0036", "famous_faces_0037", "famous_faces_0038", "famous_faces_0039", "famous_faces_0040", "famous_faces_0041", "famous_faces_0042", "famous_faces_0043", "famous_faces_0044", "famous_faces_0045", "famous_faces_0046", "famous_faces_0047", "famous_faces_0048", "famous_faces_0049", "famous_faces_0050", "famous_faces_varied_0001", "famous_faces_varied_0002", "famous_faces_varied_0003"],
        "fantasy": ["fantasy_0001", "fantasy_0002", "fantasy_0003", "fantasy_0004", "fantasy_0005", "fantasy_0006", "fantasy_0007", "fantasy_0008", "fantasy_0009", "fantasy_0010", "fantasy_0011", "fantasy_0012", "fantasy_0013", "fantasy_0014", "fantasy_0015", "fantasy_0016", "fantasy_0017", "fantasy_0018", "fantasy_0019", "fantasy_0020", "fantasy_0021", "fantasy_0022", "fantasy_0023", "fantasy_0024", "fantasy_0025", "fantasy_0026", "fantasy_0027", "fantasy_0028", "fantasy_0029", "fantasy_0030", "fantasy_0031", "fantasy_0032", "fantasy_0033", "fantasy_0034", "fantasy_0035", "fantasy_0036", "fantasy_0037", "fantasy_0038", "fantasy_0039", "fantasy_0040", "fantasy_0041", "fantasy_0042", "fantasy_0043", "fantasy_0044", "fantasy_0045", "fantasy_0046", "fantasy_0047", "fantasy_0048", "fantasy_0049", "fantasy_0050", "fantasy_0051", "fantasy_0052", "fantasy_0053", "fantasy_0054", "fantasy_varied_0001", "fantasy_varied_0002", "fantasy_varied_0003"],
        "flowers": ["flowers_0001", "flowers_0002", "flowers_0003", "flowers_0004", "flowers_0005", "flowers_0006", "flowers_0007", "flowers_0008", "flowers_0009", "flowers_0010", "flowers_0011", "flowers_0012", "flowers_0013", "flowers_0014", "flowers_0015", "flowers_0016", "flowers_0017", "flowers_0018", "flowers_0019", "flowers_0020", "flowers_0021", "flowers_0022", "flowers_0023", "flowers_0024", "flowers_0025", "flowers_0026", "flowers_0027", "flowers_0028", "flowers_0029", "flowers_0030", "flowers_0031", "flowers_0032", "flowers_0033", "flowers_0034", "flowers_0035", "flowers_0036", "flowers_0037", "flowers_0038", "flowers_0039", "flowers_0040", "flowers_0041", "flowers_0042", "flowers_0043", "flowers_0044", "flowers_0045", "flowers_0046", "flowers_0047", "flowers_0048", "flowers_0049", "flowers_0050", "flowers_varied_0001", "flowers_varied_0002", "flowers_varied_0003"],
        "geometric_patterns": ["geometric_patterns_0001", "geometric_patterns_0002", "geometric_patterns_0003", "geometric_patterns_0004", "geometric_patterns_0005", "geometric_patterns_0006", "geometric_patterns_0007", "geometric_patterns_0008", "geometric_patterns_0009", "geometric_patterns_0010", "geometric_patterns_0011", "geometric_patterns_0012", "geometric_patterns_0013", "geometric_patterns_0014", "geometric_patterns_0015", "geometric_patterns_0016", "geometric_patterns_0017", "geometric_patterns_0018", "geometric_patterns_0019", "geometric_patterns_0020", "geometric_patterns_0021", "geometric_patterns_0022", "geometric_patterns_0023", "geometric_patterns_0024", "geometric_patterns_0025", "geometric_patterns_0026", "geometric_patterns_0027", "geometric_patterns_0028", "geometric_patterns_0029", "geometric_patterns_0030", "geometric_patterns_0031", "geometric_patterns_0032", "geometric_patterns_0033", "geometric_patterns_0034", "geometric_patterns_0035", "geometric_patterns_0036", "geometric_patterns_0037", "geometric_patterns_0038", "geometric_patterns_0039", "geometric_patterns_0040", "geometric_patterns_0041", "geometric_patterns_0042", "geometric_patterns_0043", "geometric_patterns_0044", "geometric_patterns_0045", "geometric_patterns_0046", "geometric_patterns_0047", "geometric_patterns_0048", "geometric_patterns_0049", "geometric_patterns_0050", "geometric_patterns_varied_0001", "geometric_patterns_varied_0002", "geometric_patterns_varied_0003"],
        "mandalas": ["mandalas_0001", "mandalas_0002", "mandalas_0003", "mandalas_0004", "mandalas_0005", "mandalas_0006", "mandalas_0007", "mandalas_0008", "mandalas_0009", "mandalas_0010", "mandalas_0011", "mandalas_0012", "mandalas_0013", "mandalas_0014", "mandalas_0015", "mandalas_0016", "mandalas_0017", "mandalas_0018", "mandalas_0019", "mandalas_0020", "mandalas_0021", "mandalas_0022", "mandalas_0023", "mandalas_0024", "mandalas_0025", "mandalas_0026", "mandalas_0027", "mandalas_0028", "mandalas_0029", "mandalas_0030", "mandalas_0031", "mandalas_0032", "mandalas_0033", "mandalas_0034", "mandalas_0035", "mandalas_0036", "mandalas_0037", "mandalas_0038", "mandalas_0039", "mandalas_0040", "mandalas_0041", "mandalas_0042", "mandalas_0043", "mandalas_0044", "mandalas_0045", "mandalas_0046", "mandalas_0047", "mandalas_0048", "mandalas_0049", "mandalas_0050", "mandalas_varied_0001", "mandalas_varied_0002", "mandalas_varied_0003"],
        "paisley": ["paisley_0001", "paisley_0002", "paisley_0003", "paisley_0004", "paisley_0005", "paisley_0006", "paisley_0007", "paisley_0008", "paisley_0009", "paisley_0010", "paisley_0011", "paisley_0012", "paisley_0013", "paisley_0014", "paisley_0015", "paisley_0016", "paisley_0017", "paisley_0018", "paisley_0019", "paisley_0020", "paisley_0021", "paisley_0022", "paisley_0023", "paisley_0024", "paisley_0025", "paisley_0026", "paisley_0027", "paisley_0028", "paisley_0029", "paisley_0030", "paisley_0031", "paisley_0032", "paisley_0033", "paisley_0034", "paisley_0035", "paisley_0036", "paisley_0037", "paisley_0038", "paisley_0039", "paisley_0040", "paisley_0041", "paisley_0042", "paisley_0043", "paisley_0044", "paisley_0045", "paisley_0046", "paisley_0047", "paisley_0048", "paisley_0049", "paisley_0050", "paisley_varied_0001", "paisley_varied_0002", "paisley_varied_0003"],
        "pets": ["pets_0001", "pets_0002", "pets_0003", "pets_0004", "pets_0005", "pets_0006", "pets_0007", "pets_0008", "pets_0009", "pets_0010", "pets_0011", "pets_0012", "pets_0013", "pets_0014", "pets_0015", "pets_0016", "pets_0017", "pets_0018", "pets_0019", "pets_0020", "pets_0021", "pets_0022", "pets_0023", "pets_0024", "pets_0025", "pets_0026", "pets_0027", "pets_0028", "pets_0029", "pets_0030", "pets_0031", "pets_0032", "pets_0033", "pets_0034", "pets_0035", "pets_0036", "pets_0037", "pets_0038", "pets_0039", "pets_0040", "pets_0041", "pets_0042", "pets_0043", "pets_0044", "pets_0045", "pets_0046", "pets_0047", "pets_0048", "pets_0049", "pets_0050", "pets_varied_0001", "pets_varied_0002", "pets_varied_0003"],
        "sacred_geometry": ["sacred_geometry_0001", "sacred_geometry_0002", "sacred_geometry_0003", "sacred_geometry_0004", "sacred_geometry_0005", "sacred_geometry_0006", "sacred_geometry_0007", "sacred_geometry_0008", "sacred_geometry_0009", "sacred_geometry_0010", "sacred_geometry_0011", "sacred_geometry_0012", "sacred_geometry_0013", "sacred_geometry_0014", "sacred_geometry_0015", "sacred_geometry_0016", "sacred_geometry_0017", "sacred_geometry_0018", "sacred_geometry_0019", "sacred_geometry_0020", "sacred_geometry_0021", "sacred_geometry_0022", "sacred_geometry_0023", "sacred_geometry_0024", "sacred_geometry_0025", "sacred_geometry_0026", "sacred_geometry_0027", "sacred_geometry_0028", "sacred_geometry_0029", "sacred_geometry_0030", "sacred_geometry_0031", "sacred_geometry_0032", "sacred_geometry_0033", "sacred_geometry_0034", "sacred_geometry_0035", "sacred_geometry_0036", "sacred_geometry_0037", "sacred_geometry_0038", "sacred_geometry_0039", "sacred_geometry_0040", "sacred_geometry_0041", "sacred_geometry_0042", "sacred_geometry_0043", "sacred_geometry_0044", "sacred_geometry_0045", "sacred_geometry_0046", "sacred_geometry_0047", "sacred_geometry_0048", "sacred_geometry_0049", "sacred_geometry_0050", "sacred_geometry_varied_0001", "sacred_geometry_varied_0002"],
        "space": ["space_0001", "space_0002", "space_0003", "space_0004", "space_0005", "space_0006", "space_0007", "space_0008", "space_0009", "space_0010", "space_0011", "space_0012", "space_0013", "space_0014", "space_0015", "space_0016", "space_0017", "space_0018", "space_0019", "space_0020", "space_0021", "space_0022", "space_0023", "space_0024", "space_0025", "space_0026", "space_0027", "space_0028", "space_0029", "space_0030", "space_0031", "space_0032", "space_0033", "space_0034", "space_0035", "space_0036", "space_0037", "space_0038", "space_0039", "space_0040", "space_0041", "space_0042", "space_0043", "space_0044", "space_0045", "space_0046", "space_0047", "space_0048", "space_0049", "space_0050", "space_0051", "space_0052", "space_0053", "space_0054", "space_0055", "space_0056", "space_0057", "space_0058", "space_0059", "space_0060", "space_0061", "space_0062", "space_0063", "space_0064", "space_varied_0001", "space_varied_0002", "space_varied_0003"],
        "tech": ["tech_0001", "tech_0002", "tech_0003", "tech_0004", "tech_0005", "tech_0006", "tech_0007", "tech_0008", "tech_0009", "tech_0010", "tech_0011", "tech_0012", "tech_0013", "tech_0014", "tech_0015", "tech_0016", "tech_0017", "tech_0018", "tech_0019", "tech_0020", "tech_0021", "tech_0022", "tech_0023", "tech_0024", "tech_0025", "tech_0026", "tech_0027", "tech_0028", "tech_0029", "tech_0030", "tech_0031", "tech_0032", "tech_0033", "tech_0034", "tech_0035", "tech_0036", "tech_0037", "tech_0038", "tech_0039", "tech_0040", "tech_0041", "tech_0042", "tech_0043", "tech_0044", "tech_0045", "tech_0046", "tech_0047", "tech_0048", "tech_0049", "tech_0050", "tech_varied_0001", "tech_varied_0002", "tech_varied_0003"],
        "underwater": ["underwater_0001", "underwater_0002", "underwater_0003", "underwater_0004", "underwater_0005", "underwater_0006", "underwater_0007", "underwater_0008", "underwater_0009", "underwater_0010", "underwater_0011", "underwater_0012", "underwater_0013", "underwater_0014", "underwater_0015", "underwater_0016", "underwater_0017", "underwater_0018", "underwater_0019", "underwater_0020", "underwater_0021", "underwater_0022", "underwater_0023", "underwater_0024", "underwater_0025", "underwater_0026", "underwater_0027", "underwater_0028", "underwater_0029", "underwater_0030", "underwater_0031", "underwater_0032", "underwater_0033", "underwater_0034", "underwater_0035", "underwater_0036", "underwater_0037", "underwater_0038", "underwater_0039", "underwater_0040", "underwater_0041", "underwater_0042", "underwater_0043", "underwater_0044", "underwater_0045", "underwater_0046", "underwater_0047", "underwater_0048", "underwater_0049", "underwater_0050", "underwater_varied_0001", "underwater_varied_0002", "underwater_varied_0003"],
    ]

    /// Load a PNG or JPG image from the bundle
    static func loadImage(named name: String) -> UIImage? {
        let cleanName = name.replacingOccurrences(of: ".png", with: "").replacingOccurrences(of: ".jpg", with: "")

        // Try PNG from Resources/Imagens
        if let path = Bundle.main.path(forResource: cleanName, ofType: "png", inDirectory: "Resources/Imagens") {
            return UIImage(contentsOfFile: path)
        }
        // Try PNG without directory
        if let path = Bundle.main.path(forResource: cleanName, ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        // Try JPG fallback
        if let path = Bundle.main.path(forResource: cleanName, ofType: "jpg", inDirectory: "Resources/Imagens") {
            return UIImage(contentsOfFile: path)
        }
        if let path = Bundle.main.path(forResource: cleanName, ofType: "jpg") {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    /// Load the cover image for a category (uses the first image)
    static func loadCover(for category: String) -> UIImage? {
        guard let firstImage = categoryImages[category]?.first else { return nil }
        return loadImage(named: firstImage)
    }

    /// Load the display image for a drawing
    static func loadDrawing(named name: String) -> UIImage? {
        return loadImage(named: name)
    }
}
