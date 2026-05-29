import Foundation
import SwiftData
import UIKit

@Model
final class RoomSummary {
    var id: UUID
    var emotion: String?   // nil = Overall Room
    var imageURL: String?
    var imageData: Data?
    var imagePath: String?
    var updatedAt: Date

    // FIX: Changed 'Emotion' to 'EntryEmotion' in the init
    init(emotion: EntryEmotion?, imageURL: String? = nil, imageData: Data? = nil, imagePath: String? = nil) {
        self.id = UUID()
        self.emotion = emotion?.rawValue
        self.imageURL = imageURL
        self.imageData = imageData
        self.imagePath = imagePath
        self.updatedAt = Date() // FIX: Explicit Date() to avoid 'now' inference issues
    }

    // FIX: Updated to return EntryEmotion
    var emotionEnum: EntryEmotion? {
        guard let e = emotion else { return nil }
        return EntryEmotion(rawValue: e)
    }

    var isOverall: Bool { emotion == nil }

    var summaryImage: UIImage? {
        if let path = imagePath, let img = ImageStorageService.shared.loadImage(relativePath: path) {
            return img
        }
        if let data = imageData {
            return UIImage(data: data)
        }
        return nil
    }
}
