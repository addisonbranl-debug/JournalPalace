//
//  JournalPalacetestApp.swift
//  JournalPalacetest
//
//  Created by Tola Oshomoji on 3/13/26.
//
import SwiftUI
import SwiftData
@main
struct JournalPalacetestApp: App {
    
    @State private var generationService: ExhibitGenerationService

    init() {
        print("Final Check - Token is: \(Secrets.huggingFaceToken)") // Check this in the console!
        let realAI = HuggingFaceImageService(apiKey: Secrets.huggingFaceToken)
        _generationService = State(initialValue: ExhibitGenerationService(aiService: realAI))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(generationService)
        }
        .modelContainer(for: [JournalEntry.self, RoomSummary.self, UserProfile.self])
    }
}
