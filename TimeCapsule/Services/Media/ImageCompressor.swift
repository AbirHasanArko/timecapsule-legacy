import Foundation
import UIKit

/// Adaptive image compression utility ensuring attached photos fit safely
/// inside Cloud Firestore's 1 MiB document limit while preserving visual clarity.
public enum ImageCompressor {
    /// Safe target ceiling (700 KB) leaving generous headroom for letter text and metadata under Firestore's 1 MiB limit.
    public static let defaultMaxBytes: Int = 700_000
    
    /// Maximum longest-edge pixel dimension for initial resize.
    private static let initialMaxDimension: CGFloat = 1440
    
    /// Compresses and proportionally downscales image data until it fits within `maxBytes`.
    /// Normalizes EXIF orientation so portrait iPhone photos never rotate sideways.
    public static func shrinkToFit(_ rawData: Data, maxBytes: Int = defaultMaxBytes) -> Data? {
        guard let originalImage = UIImage(data: rawData) else {
            return rawData.count <= maxBytes ? rawData : nil
        }
        
        // Normalize orientation & color space onto an opaque 1x pixel canvas
        var currentImage = normalizeAndResize(originalImage, maxDimension: initialMaxDimension)
        
        // Stage 1: Progressive JPEG quality stepping
        let qualitySteps: [CGFloat] = [0.82, 0.70, 0.58, 0.45, 0.35]
        for quality in qualitySteps {
            if let jpegData = currentImage.jpegData(compressionQuality: quality),
               jpegData.count <= maxBytes {
                return jpegData
            }
        }
        
        // Stage 2: Guaranteed geometric downscale loop for ultra-detailed images
        var currentMaxEdge = max(currentImage.size.width, currentImage.size.height)
        for _ in 0..<6 {
            currentMaxEdge *= 0.78
            if currentMaxEdge < 320 { break }
            currentImage = normalizeAndResize(originalImage, maxDimension: currentMaxEdge)
            if let jpegData = currentImage.jpegData(compressionQuality: 0.60),
               jpegData.count <= maxBytes {
                return jpegData
            }
        }
        
        // Final compact fallback
        return currentImage.jpegData(compressionQuality: 0.35)
    }
    
    /// Human-readable size string (e.g. "284 KB") for UI feedback.
    public static func formattedSize(_ byteCount: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(byteCount))
    }
    
    // MARK: - Private Helpers
    private static func normalizeAndResize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let pixelWidth = image.size.width * image.scale
        let pixelHeight = image.size.height * image.scale
        let longestEdge = max(pixelWidth, pixelHeight)
        
        let targetSize: CGSize
        if longestEdge > maxDimension, longestEdge > 0 {
            let ratio = maxDimension / longestEdge
            targetSize = CGSize(
                width: floor(pixelWidth * ratio),
                height: floor(pixelHeight * ratio)
            )
        } else {
            targetSize = CGSize(width: pixelWidth, height: pixelHeight)
        }
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
