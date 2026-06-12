import SwiftUI

struct ResultsView: View {

    @EnvironmentObject var viewModel: TranslateViewModel

    // sort and filter state
    @State private var sortNewestFirst = true
    @State private var selectedDialect = "All"
    @State private var selectedTone = "All"
    @State private var favoritesOnly = false

    let dialects = ["All", "Mexico", "Spain", "Argentina", "Colombia", "General"]
    let tones = ["All", "Formal", "Casual", "Slang"]

    // applies the current sort and filter to the full history list
    var filteredHistory: [TranslationResult] {
        var results = viewModel.history

        if favoritesOnly {
            results = results.filter { $0.isFavorited }
        }

        if selectedDialect != "All" {
            results = results.filter { $0.dialect == selectedDialect }
        }

        if selectedTone != "All" {
            results = results.filter { $0.tone.lowercased() == selectedTone.lowercased() }
        }

        return results.sorted {
            sortNewestFirst ? $0.date > $1.date : $0.date < $1.date
        }
    }

    var body: some View {

        NavigationStack {
            VStack(spacing: 0) {

                // header - matches the other tabs
                VStack(spacing: 4) {
                    Text("History")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                    Text("Your past translations")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 56)
                .padding(.bottom, 20)
                .background(polyGreen.ignoresSafeArea(edges: .top))

                // sort toggle
                HStack {
                    Text("Sort:")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Picker("", selection: $sortNewestFirst) {
                        Text("Newest").tag(true)
                        Text("Oldest").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
                .padding(.top, 12)

                // dialect filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(dialects, id: \.self) { dialect in
                            Button(action: { selectedDialect = dialect }) {
                                Text(dialect)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedDialect == dialect ? polyGreen : Color(.systemGray5))
                                    .foregroundColor(selectedDialect == dialect ? .white : .primary)
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                // tone + favorites filter chips on the same row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {

                        // favorites chip
                        Button(action: { favoritesOnly.toggle() }) {
                            HStack(spacing: 4) {
                                Image(systemName: favoritesOnly ? "star.fill" : "star")
                                Text("Favorites")
                            }
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(favoritesOnly ? Color.orange : Color(.systemGray5))
                            .foregroundColor(favoritesOnly ? .white : .primary)
                            .cornerRadius(16)
                        }

                        ForEach(tones, id: \.self) { tone in
                            Button(action: { selectedTone = tone }) {
                                Text(tone)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedTone == tone ? toneColor(tone) : Color(.systemGray5))
                                    .foregroundColor(selectedTone == tone ? .white : .primary)
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }

                Divider()

                // empty state
                if filteredHistory.isEmpty {
                    Spacer()
                    Text("No translations yet.")
                        .foregroundColor(.gray)
                    Text("Translate something and it will show here.")
                        .foregroundColor(.gray)
                        .font(.footnote)
                    Spacer()
                } else {
                    List {
                        ForEach(filteredHistory) { result in
                            // tap to push to full detail view
                            NavigationLink(destination: TranslationDetailView(result: result)
                                .environmentObject(viewModel)
                                .environmentObject(AppSettings())
                            ) {
                                VStack(alignment: .leading, spacing: 6) {

                                    // dialect + tone on the same row
                                    HStack {
                                        Text(result.dialect + " Spanish")
                                            .font(.caption)
                                            .foregroundColor(polyGreen)
                                        Spacer()
                                        if result.isFavorited {
                                            Image(systemName: "star.fill")
                                                .font(.caption)
                                                .foregroundColor(.orange)
                                        }
                                        Text(result.tone)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(toneColor(result.tone).opacity(0.15))
                                            .foregroundColor(toneColor(result.tone))
                                            .cornerRadius(8)
                                    }

                                    Text("English: \(result.originalText)")
                                        .font(.subheadline)
                                        .bold()

                                    Text("Standard: \(result.standardTranslation)")
                                        .font(.subheadline)

                                    // join slang variations so they fit on one line
                                    Text("Slang: \(result.slangVariations.joined(separator: " / "))")
                                        .font(.subheadline)
                                        .foregroundColor(polyGreen)

                                    Text(result.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { indexSet in
                            // map delete indexes back to the full history since filteredHistory is a subset
                            let idsToDelete = indexSet.map { filteredHistory[$0].id }
                            viewModel.history.removeAll { idsToDelete.contains($0.id) }
                            History.save(viewModel.history)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .ignoresSafeArea(edges: .top)
        }
    }

    func toneColor(_ tone: String) -> Color {
        switch tone.lowercased() {
        case "formal": return .blue
        case "casual": return polyGreen
        case "slang": return .orange
        default: return .gray
        }
    }
}

#Preview {
    ResultsView()
        .environmentObject(TranslateViewModel())
}
