// Services/ExhibitGenerationService.swift
// Orchestrates entry exhibit + room summary generation.

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class ExhibitGenerationService {

    var isGenerating: Bool = false
    var isAccepting: Bool = false
    var exhibitReady: Bool = false
    var pendingEntry: JournalEntry?
    var allEntriesSnapshot: [JournalEntry] = []
    var error: String?
    
    var journalResetToken: UUID = UUID()
    var showExhibitTab: Bool = false

    private let aiService: AIImageServiceProtocol

    init(aiService: AIImageServiceProtocol) {
        self.aiService = aiService
    }

    // MARK: - Phase 1: Generate individual exhibit with Palace Context

    // MARK: - Dual-Track Manifestation
        func generateExhibit(
            for entry: JournalEntry,
            allEntries: [JournalEntry],
            modelContext: ModelContext
        ) {
            guard !isGenerating else { return }
            isGenerating = true

            Task { @MainActor in
                do {
                    // TRACK 1: THE INDIVIDUAL RELIC
                    // Focuses 100% on the entry (e.g., the Dog)
                    let relicPrompt = """
                    STYLE: Persona 5 inspired, realistic colors.
                    TASK: Design a singular ARTIFACT representing: "\(entry.text)".
                    Frame it as a standalone treasure on a black pedestal.
                    """
                    
                    let relicURL = try await aiService.generateImage(prompt: relicPrompt)
                    let relicData = try await aiService.fetchImageData(from: relicURL)
                    entry.exhibitImageData = relicData

                    // TRACK 2: THE EVOLVING MASTER MURAL
                    // This uses the ENTIRE history to update one "Big Picture"
                    let fullHistory = allEntries.map { $0.text }.joined(separator: " | ")
                    
                    let muralPrompt = """
                    ACT AS A MASTER PAINTER.
                    STYLE: A massive, complex, interconnected mural in Velvet Blue and Archive Gold.
                    TASK: Update the 'Master Life Exhibit'. 
                    HISTORY: \(fullHistory)
                    LATEST ADDITION: "\(entry.text)"
                    INSTRUCTIONS: Seamlessly weave the new theme into the existing master mural. 
                    The image should look like an evolving map of a person's soul and emotional state.
                    """
                    
                    let muralURL = try await aiService.generateImage(prompt: muralPrompt)
                    let muralData = try await aiService.fetchImageData(from: muralURL)
                    
                    // Save this to the special "Grand Room" summary
                    upsertRoomSummary(emotion: .neutral, imageData: muralData, context: modelContext)

                    entry.isConfirmed = true
                    try modelContext.save()
                    
                    isGenerating = false
                } catch {
                    isGenerating = false
                }
            }
        }
    // MARK: - Phase 2: Accept exhibit + Update Room Hierarchies

    func acceptExhibit(modelContext: ModelContext) {
        guard let entry = pendingEntry else { return }
        isAccepting = true
        exhibitReady = false
        error = nil

        Task { @MainActor in
            do {
                // Phase 2a: Update the specific Emotion Wing
                // We grab all previous texts for this emotion so the "Room" grows.
                let sameEmotionEntries = allEntriesSnapshot
                    .filter { $0.emotion == entry.emotion && $0.id != entry.id }
                    .map(\.text) + [entry.text]
                
                let roomPrompt = "A grand surrealist museum room representing the collective memory of \(entry.emotionEnum.rawValue). Based on: \(sameEmotionEntries.joined(separator: ", ")). Persona 5 Style."
                
                let roomImageURL = try await aiService.generateImage(prompt: roomPrompt)
                let roomImageData = try await aiService.fetchImageData(from: roomImageURL)
                upsertRoomSummary(emotion: entry.emotionEnum, imageData: roomImageData, context: modelContext)

                // Phase 2b: Update the "Grand Entrance" (Overall Museum)
                let allTexts = allEntriesSnapshot.map(\.text) + [entry.text]
                let overallPrompt = "The exterior of a massive, evolving Persona 5 style palace containing these themes: \(allTexts.joined(separator: ", "))"
                
                let overallURL = try await aiService.generateImage(prompt: overallPrompt)
                let overallData = try await aiService.fetchImageData(from: overallURL)
                upsertRoomSummary(emotion: .neutral, imageData: overallData, context: modelContext)

                // Confirm and clear
                entry.isConfirmed = true
                try modelContext.save()

                pendingEntry = nil
                allEntriesSnapshot = []
                isAccepting = false
                showExhibitTab = false
                journalResetToken = UUID()
            } catch {
                self.error = error.localizedDescription
                isAccepting = false
                exhibitReady = true
            }
        }
    }

    func discardAndEdit() -> JournalEntry? {
        let entry = pendingEntry
        pendingEntry = nil
        allEntriesSnapshot = []
        exhibitReady = false
        isGenerating = false
        isAccepting = false
        showExhibitTab = false
        return entry
    }

    private func upsertRoomSummary(emotion: EntryEmotion, imageData: Data, context: ModelContext) {
        print("🏠 Updating Museum Room for: \(emotion.rawValue)")
        let emotionRaw = emotion.rawValue
        let descriptor = FetchDescriptor<RoomSummary>()
        let all = (try? context.fetch(descriptor)) ?? []
        let relativePath = try? ImageStorageService.shared.save(data: imageData)

        if let existing = all.first(where: { $0.emotion == emotionRaw }) {
            if let oldPath = existing.imagePath {
                ImageStorageService.shared.delete(relativePath: oldPath)
            }
            existing.imageData = imageData
            existing.imagePath = relativePath
            existing.updatedAt = .now
        } else {
            let summary = RoomSummary(emotion: emotion, imageData: imageData, imagePath: relativePath)
            context.insert(summary)
        }
    }
}
