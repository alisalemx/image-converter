import Foundation

enum OutputFormat: String, CaseIterable, Identifiable {
    case jpeg = "JPG"
    case png = "PNG"

    var id: String { rawValue }

    var fileExtension: String {
        switch self {
        case .jpeg: return "jpg"
        case .png: return "png"
        }
    }

    var supportsQuality: Bool {
        switch self {
        case .jpeg: return true
        case .png: return false
        }
    }
}

struct ConversionResult: Identifiable {
    let id = UUID()
    let sourceURL: URL
    let outputURL: URL?
    let success: Bool
    let errorMessage: String?
}
