import Foundation
import ImageIO
import UniformTypeIdentifiers

final class ImageConverter {

    enum ConversionError: LocalizedError {
        case failedToCreateSource
        case failedToCreateImage
        case failedToCreateDestination
        case failedToFinalize
        case unsupportedFormat

        var errorDescription: String? {
            switch self {
            case .failedToCreateSource:
                return "Failed to read the image file"
            case .failedToCreateImage:
                return "Failed to decode the image"
            case .failedToCreateDestination:
                return "Failed to create output file"
            case .failedToFinalize:
                return "Failed to write the converted image"
            case .unsupportedFormat:
                return "Unsupported image format"
            }
        }
    }

    static func convert(
        fileURL: URL,
        to format: OutputFormat,
        quality: Double,
        outputFolder: URL
    ) throws -> URL {
        guard let source = CGImageSourceCreateWithURL(fileURL as CFURL, nil) else {
            throw ConversionError.failedToCreateSource
        }

        guard let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw ConversionError.failedToCreateImage
        }

        let outputURL = generateOutputURL(for: fileURL, format: format, in: outputFolder)

        let utType: CFString
        switch format {
        case .jpeg:
            utType = UTType.jpeg.identifier as CFString
        case .png:
            utType = UTType.png.identifier as CFString
        }

        guard let destination = CGImageDestinationCreateWithURL(
            outputURL as CFURL,
            utType,
            1,
            nil
        ) else {
            throw ConversionError.failedToCreateDestination
        }

        var options: [CFString: Any] = [:]

        if format == .jpeg {
            options[kCGImageDestinationLossyCompressionQuality] = quality
        }

        if let sourceProperties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) {
            options[kCGImageDestinationMergeMetadata] = true
            CGImageDestinationAddImage(destination, cgImage, sourceProperties)
        } else {
            CGImageDestinationAddImage(destination, cgImage, options as CFDictionary)
        }

        if !options.isEmpty && options[kCGImageDestinationLossyCompressionQuality] != nil {
            CGImageDestinationSetProperties(destination, options as CFDictionary)
        }

        guard CGImageDestinationFinalize(destination) else {
            throw ConversionError.failedToFinalize
        }

        return outputURL
    }

    private static func generateOutputURL(for inputURL: URL, format: OutputFormat, in outputFolder: URL) -> URL {
        let baseName = inputURL.deletingPathExtension().lastPathComponent
        let newExtension = format.fileExtension

        var outputURL = outputFolder.appendingPathComponent("\(baseName).\(newExtension)")
        var counter = 1

        while FileManager.default.fileExists(atPath: outputURL.path) {
            outputURL = outputFolder.appendingPathComponent("\(baseName)_\(counter).\(newExtension)")
            counter += 1
        }

        return outputURL
    }

    static func isHEICFile(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        return ext == "heic" || ext == "heif"
    }
}
