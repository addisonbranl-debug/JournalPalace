// Views/ProfileView.swift





import SwiftUI
import SwiftData

struct ProfileView: View {
    // 1. DATA QUERIES
    @Query private var profiles: [UserProfile]
    @Query private var roomSummaries: [RoomSummary]
    @Query(filter: #Predicate<JournalEntry> { $0.isConfirmed }) private var manifestedEntries: [JournalEntry]
    
    // 2. THEME COLORS
    private let archiveGold = Color(red: 0.85, green: 0.7, blue: 0.3)
    private let velvetBlue = Color(red: 0.05, green: 0.15, blue: 0.4)
    private let deepSpace = Color(red: 0.02, green: 0.04, blue: 0.08)

    // 3. COMPUTED PROPERTIES
    var user: UserProfile? { profiles.first }
    
    var emotionStats: [(name: String, count: Int)] {
        // Using 'EntryEmotion' to match your project's specific type
        let categories = EntryEmotion.allCases
        return categories.map { category in
            // FIX: Comparing category.rawValue (String) to entry.emotion (String)
            let count = manifestedEntries.filter { $0.emotion == category.rawValue }.count
            return (category.rawValue, count)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                deepSpace.ignoresSafeArea()
                
                // Blueprint Grid
                Canvas { context, size in
                    for x in stride(from: 0, to: size.width, by: 40) {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        context.stroke(path, with: .color(velvetBlue.opacity(0.2)), lineWidth: 0.5)
                    }
                    for y in stride(from: 0, to: size.height, by: 40) {
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        context.stroke(path, with: .color(velvetBlue.opacity(0.2)), lineWidth: 0.5)
                    }
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 30) {
                        
                        // --- PROFILE HEADER ---
                        VStack(spacing: 8) {
                            if let masterMural = roomSummaries.first(where: { $0.emotion == "Neutral" }),
                               let data = masterMural.imageData,
                               let uiImage = UIImage(data: data) {
                                
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 110, height: 110)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(archiveGold, lineWidth: 2))
                                    .shadow(color: archiveGold.opacity(0.4), radius: 12)
                            } else {
                                Circle()
                                    .stroke(archiveGold.opacity(0.3), lineWidth: 2)
                                    .frame(width: 110, height: 110)
                                    .overlay(Image(systemName: "person.fill").foregroundColor(archiveGold))
                            }

                            Text(user?.name.isEmpty == false ? user!.name : "NEW CURATOR")
                                .font(.system(size: 24, weight: .black, design: .monospaced))
                                .foregroundColor(archiveGold)
                            
                            Text("@\(user?.username.isEmpty == false ? user!.username : "unknown_soul")")
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundColor(archiveGold.opacity(0.6))
                            
                            if let bio = user?.bio, !bio.isEmpty {
                                Text(bio)
                                    .font(.system(size: 13, design: .serif).italic())
                                    .foregroundColor(.white.opacity(0.7))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                        }
                        .padding(.top, 40)

                        // --- MAIN STATS ---
                        HStack(spacing: 0) {
                            StatItem(label: "ARTIFACTS", value: "\(manifestedEntries.count)", color: archiveGold)
                            Rectangle().fill(archiveGold.opacity(0.3)).frame(width: 1, height: 40)
                            StatItem(label: "PALACE RANK", value: "LVL \(manifestedEntries.count / 5 + 1)", color: archiveGold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(velvetBlue.opacity(0.15))
                        .border(archiveGold)
                        .padding(.horizontal)

                        // --- EMOTIONAL ARCHIVE ---
                        VStack(alignment: .leading, spacing: 12) {
                            Text("EMOTIONAL ARCHIVE")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(archiveGold.opacity(0.8))
                                .padding(.horizontal)

                            VStack(spacing: 0) {
                                ForEach(emotionStats, id: \.name) { stat in
                                    HStack {
                                        Text(stat.name.uppercased())
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        Spacer()
                                        Text("\(stat.count)")
                                            .font(.system(size: 16, weight: .black, design: .monospaced))
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 14)
                                    .foregroundColor(stat.count > 0 ? archiveGold : archiveGold.opacity(0.3))
                                    
                                    if stat.name != emotionStats.last?.name {
                                        Rectangle()
                                            .fill(archiveGold.opacity(0.15))
                                            .frame(height: 1)
                                            .padding(.horizontal)
                                    }
                                }
                            }
                            .background(Color.black.opacity(0.4))
                            .border(archiveGold.opacity(0.3))
                            .padding(.horizontal)
                        }

                        Spacer(minLength: 60)
                    }
                }
            }
            .navigationTitle("PERSONA")
            .toolbarBackground(deepSpace, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Local Subview
struct StatItem: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .monospaced))
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .opacity(0.7)
        }
        .frame(maxWidth: .infinity)
        .foregroundColor(color)
    }
}
