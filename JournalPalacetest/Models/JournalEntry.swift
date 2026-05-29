import Foundation
import SwiftData
import SwiftUI

// 1. Define this OUTSIDE the class so the entire app can see it
enum EntryEmotion: String, Codable, CaseIterable {
    case neutral = "Neutral"
    case happy = "Happy"
    case sad = "Sad"
    case anger = "Anger"
    case anxiety = "Anxiety"

    // FIX FOR MUSEUMVIEW (Screenshot 4:33 PM)
    var roomName: String {
        switch self {
        case .neutral: return "Hall of Silence"
        case .happy: return "Gallery of Joy"
        case .sad: return "Chamber of Tears"
        case .anger: return "Forge of Resentment"
        case .anxiety: return "Corridor of Whispers"
        }
    }

    // FIX FOR SEARCHVIEW (Screenshot 4:31 PM)
    var icon: String {
        switch self {
        case .neutral: return "😶"
        case .happy: return "😊"
        case .sad: return "😢"
        case .anger: return "😡"
        case .anxiety: return "😰"
        }
    }

    var color: Color {
        switch self {
        case .neutral: return .gray
        case .happy: return .yellow
        case .sad: return .blue
        case .anger: return .red
        case .anxiety: return .purple
        }
    }
}
@Model
class JournalEntry {
    var date: Date
    var text: String
    var emotion: String
    var isConfirmed: Bool
    
    // AI & Storage Fields (Fixes errors in ExhibitGenerationService)
    var aiSummary: String
    var exhibitImageURL: String
    var exhibitImageData: Data?
    var exhibitImagePath: String?

    // Computed property for easy access to Enum features
    var emotionEnum: EntryEmotion {
        EntryEmotion(rawValue: emotion) ?? .neutral
    }

    // Fixes "No member 'summary'" error in MuseumView
    var summary: String {
        aiSummary.isEmpty ? String(text.prefix(100)) : aiSummary
    }

    init(text: String, emotion: String, isConfirmed: Bool = false, aiSummary: String = "") {
        self.date = Date()
        self.text = text
        self.emotion = emotion
        self.isConfirmed = isConfirmed
        self.aiSummary = aiSummary
        self.exhibitImageURL = ""
        self.exhibitImageData = nil
        self.exhibitImagePath = nil
    }
}
