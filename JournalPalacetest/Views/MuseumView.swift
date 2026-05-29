import SwiftUI
import SwiftData


struct MuseumView: View {
    // 1. Fetch all entries from the database
    @Query(sort: \JournalEntry.date, order: .reverse) private var allEntries: [JournalEntry]
    
    // 2. Fetch the Master Mural (The second larger image)
    @Query private var roomSummaries: [RoomSummary]
    
    // 3. The "Bouncer" – only 5 newest artifacts visible
    var displayedEntries: [JournalEntry] {
        Array(allEntries.prefix(5))
    }
    
    @State private var expandedID: PersistentIdentifier?
    
    // Theme Colors
    private let museumGold = Color(red: 0.85, green: 0.7, blue: 0.3)
    private let deepVault = Color.black

    var body: some View {
        NavigationStack {
            ZStack {
                deepVault.ignoresSafeArea()
                
                // Background Grid
                MuseumGrid(color: museumGold.opacity(0.1))

                ScrollView {
                    VStack(spacing: 40) {
                        
                        // --- SECTION 1: RECENT ARTIFACTS ---
                        VStack(spacing: 20) {
                            HStack {
                                Text("RECENT MANIFESTATIONS")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(museumGold.opacity(0.7))
                                Spacer()
                                Text("\(allEntries.count) TOTAL")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(museumGold.opacity(0.4))
                            }
                            .padding(.horizontal)

                            if displayedEntries.isEmpty {
                                ContentUnavailableView(
                                    "The Vault is Empty",
                                    systemImage: "lock.rect.stack",
                                    description: Text("Confirm journal entries to manifest them here.")
                                )
                                .foregroundStyle(museumGold)
                            } else {
                                ForEach(displayedEntries) { entry in
                                    MuseumCard(
                                        entry: entry,
                                        isExpanded: expandedID == entry.persistentModelID
                                    )
                                    .onLongPressGesture(minimumDuration: 0.5) {
                                        handleExpansion(for: entry)
                                    }
                                }
                                
                                if allEntries.count > 5 {
                                    Text("ONLY THE 5 MOST RECENT MEMORIES ARE MANIFESTED")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(museumGold.opacity(0.4))
                                        .padding(.top, 10)
                                }
                            }
                        }

                        // --- SECTION 2: THE MASTER LIFE EXHIBIT (The Big Picture) ---
                        if let masterMural = roomSummaries.first(where: { $0.emotion == "Neutral" }),
                           let data = masterMural.imageData,
                           let uiImage = UIImage(data: data) {
                            
                            VStack(alignment: .leading, spacing: 15) {
                                Divider()
                                    .background(museumGold.opacity(0.3))
                                    .padding(.horizontal)

                                Text("THE MASTER LIFE EXHIBIT")
                                    .font(.system(size: 14, weight: .black, design: .monospaced))
                                    .foregroundColor(museumGold)
                                    .padding(.horizontal)
                                
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 300)
                                    .clipped()
                                    .border(museumGold)
                                    .padding(.horizontal)
                                
                                Text("A synthesized reflection of your cumulative history.")
                                    .font(.system(size: 11, weight: .medium, design: .serif).italic())
                                    .foregroundColor(.white.opacity(0.5))
                                    .padding(.horizontal)
                            }
                            .padding(.vertical, 20)
                        }
                    }
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("THE VAULT")
        }
    }
    
    private func handleExpansion(for entry: JournalEntry) {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            if expandedID == entry.persistentModelID {
                expandedID = nil
            } else {
                expandedID = entry.persistentModelID
                generator.impactOccurred()
            }
        }
    }
}

// MARK: - Subviews

struct MuseumCard: View {
    let entry: JournalEntry
    let isExpanded: Bool
    let gold = Color(red: 0.85, green: 0.7, blue: 0.3)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(entry.date.formatted(.dateTime.month().day().year()))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                
                Spacer()
                
                Text(entry.emotionEnum.roomName.uppercased())
                    .font(.system(size: 10, weight: .black))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(gold)
                    .foregroundColor(.black)
            }
            .foregroundColor(gold)

            if isExpanded {
                ExpandedContent(entry: entry, gold: gold)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    ))
            } else {
                Text(entry.summary)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(3)
                    .italic()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.05))
        .border(gold)
        .shadow(color: isExpanded ? gold.opacity(0.3) : .clear, radius: 15)
    }
}

struct ExpandedContent: View {
    let entry: JournalEntry
    let gold: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if let data = entry.exhibitImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .border(gold)
            } else {
                Rectangle()
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 200)
                    .overlay(
                        Text("MANIFESTING RELIC...")
                            .font(.caption.monospaced())
                            .foregroundColor(gold.opacity(0.5))
                    )
            }
            
            Text(entry.text)
                .font(.system(.body, design: .serif))
                .foregroundColor(.white)
                .lineSpacing(4)
        }
    }
}

struct MuseumGrid: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            for x in stride(from: 0, to: size.width, by: 30) {
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(path, with: .color(color), lineWidth: 0.3)
            }
            for y in stride(from: 0, to: size.height, by: 30) {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(color), lineWidth: 0.3)
            }
        }
        .ignoresSafeArea()
    }
}
