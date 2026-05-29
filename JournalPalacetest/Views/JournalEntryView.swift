// Views/JournalEntryView.swift
import SwiftUI
import SwiftData

struct JournalEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    // 1. Link to the AI Service
    @Environment(ExhibitGenerationService.self) private var generationService
    
    // 2. Link to all entries so the AI has context
    @Query(sort: \JournalEntry.date, order: .reverse) private var allEntries: [JournalEntry]
    
    
    var editingEntry: JournalEntry?
    @State private var journalText: String = ""
    @State private var selectedEmotion: String = "Neutral"
    
    // THE NEW PALETTE
    let velvetBlue = Color(red: 0.05, green: 0.15, blue: 0.4) // Deep Royal Blue
    let archiveGold = Color(red: 0.85, green: 0.7, blue: 0.3)  // Muted Gold
    let deepSpace = Color(red: 0.02, green: 0.04, blue: 0.08)
    
    let emotions = ["Neutral", "Happy", "Sad", "Anger", "Anxiety", "Surprise", "Fear"]
    
    var body: some View {
        ZStack {
            // 1. DEPTH BACKGROUND
            deepSpace.ignoresSafeArea()
            
            // Gold Speed Lines (Keep the P5 energy, but change the color)
            P5SpeedLines()
                .stroke(archiveGold.opacity(0.1), lineWidth: 1)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // 2. GOLD-TIPPED EMOTION SELECTOR
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(emotions, id: \.self) { emotion in
                            Button(action: { selectedEmotion = emotion }) {
                                Text(emotion.uppercased())
                                    .font(.system(size: 12, weight: .black))
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 8)
                                    .background(
                                        ZStack {
                                            if selectedEmotion == emotion {
                                                archiveGold
                                            } else {
                                                velvetBlue.opacity(0.4)
                                            }
                                        }
                                    )
                                    .foregroundColor(selectedEmotion == emotion ? .black : archiveGold)
                                    .overlay(
                                        Rectangle().stroke(archiveGold, lineWidth: 1)
                                    )
                                    .rotationEffect(.degrees(-1.5))
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 20)
                
                // 3. THE ARCHIVE TERMINAL
                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(velvetBlue.opacity(0.1))
                        .overlay(
                            Rectangle()
                                .stroke(archiveGold.opacity(0.4), lineWidth: 2)
                        )
                    
                    if journalText.isEmpty {
                        Text("RECORDING TO ARCHIVE...")
                            .font(.system(size: 18, weight: .black))
                            .italic()
                            .foregroundColor(archiveGold.opacity(0.3))
                            .padding(25)
                    }
                    
                    TextEditor(text: $journalText)
                        .scrollContentBackground(.hidden)
                        .padding(20)
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .accentColor(archiveGold)
                }
                .padding(.horizontal)
                
                // 4. THE GOLDEN SUBMIT
                Button(action: { saveAndSettle() }) {
                    HStack {
                        Text("COMMIT TO MEMORY")
                            .font(.system(size: 18, weight: .black))
                            .italic()
                        Spacer()
                        Image(systemName: "sparkles") // Gold theme needs sparkles
                    }
                    .padding()
                    .foregroundColor(.black)
                    .background(archiveGold)
                    .clipShape(P5ButtonShape())
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }
    
    private func saveAndSettle() {
        guard !journalText.isEmpty else { return }
        
        // 1. Create the entry (Starts as NOT confirmed so the AI can work)
        let newEntry = JournalEntry(text: journalText, emotion: selectedEmotion, isConfirmed: false)
        
        // 2. Save it
        modelContext.insert(newEntry)
        
        // 3. TRIGGER THE AI (Hand the ticket to the chef)
        generationService.generateExhibit(
            for: newEntry,
            allEntries: allEntries,
            modelContext: modelContext
        )
        
        dismiss()
    }
    
    // Helpers for the P5 aesthetic
    struct P5SpeedLines: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            for i in stride(from: -rect.height, through: rect.width + rect.height, by: 50) {
                path.move(to: CGPoint(x: i, y: 0))
                path.addLine(to: CGPoint(x: i + rect.height * 0.4, y: rect.height))
            }
            return path
        }
    }
    
    struct P5ButtonShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: rect.width * 0.98, y: rect.height * 0.15))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: rect.width * 0.02, y: rect.height * 0.85))
            path.closeSubpath()
            return path
        }
    }
}
