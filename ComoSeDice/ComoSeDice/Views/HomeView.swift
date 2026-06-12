import SwiftUI

// cal poly green used throughout the app
let polyGreen = Color(red: 0.082, green: 0.278, blue: 0.204)

struct HomeView: View {

    @EnvironmentObject var viewModel: TranslateViewModel

    // dialect options with flag and short description
    let dialects: [(name: String, flag: String, description: String)] = [
        ("Mexico",    "🇲🇽", "Rich in slang, warm and expressive"),
        ("Spain",     "🇪🇸", "Distinct accent, vosotros verb forms"),
        ("Argentina", "🇦🇷", "Italian influence, uses vos instead of tú"),
        ("Colombia",  "🇨🇴", "Clear and polite, widely understood"),
        ("General",   "🌎", "Neutral Latin American, understood everywhere")
    ]

    var body: some View {

        ScrollView {
            VStack(spacing: 0) {

                // header banner
                ZStack {
                    polyGreen
                        .ignoresSafeArea(edges: .top)

                    VStack(spacing: 6) {
                        Text("¿Cómo se dice?")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)

                        Text("Learn real conversational Spanish")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 56)
                    .padding(.bottom, 20)
                }

                VStack(spacing: 16) {

                    // dialect picker label
                    Text("Choose your dialect")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 20)

                    // one card per dialect
                    ForEach(dialects, id: \.name) { dialect in
                        Button(action: {
                            viewModel.selectedDialect = dialect.name
                        }) {
                            HStack(spacing: 14) {

                                Text(dialect.flag)
                                    .font(.system(size: 28))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(dialect.name)
                                        .font(.headline)
                                        .foregroundColor(viewModel.selectedDialect == dialect.name ? .white : .primary)

                                    Text(dialect.description)
                                        .font(.caption)
                                        .foregroundColor(viewModel.selectedDialect == dialect.name ? .white.opacity(0.85) : .gray)
                                }

                                Spacer()

                                if viewModel.selectedDialect == dialect.name {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.white)
                                }
                            }
                            .padding()
                            .background(viewModel.selectedDialect == dialect.name ? polyGreen : Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    // stats card showing total translations and practice sessions
                    HStack(spacing: 0) {

                        // translations count
                        VStack(spacing: 4) {
                            Text("\(viewModel.history.count)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(polyGreen)
                            Text("Translations")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)

                        Divider()
                            .frame(height: 40)

                        // practice sessions count
                        VStack(spacing: 4) {
                            Text("\(PracticeHistory.load().count)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(polyGreen)
                            Text("Practice Sessions")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
                    .padding(.horizontal)

                    // nudge to go translate
                    Text("Head to the Translate tab to get started")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .padding(.top, 8)
                        .padding(.bottom, 30)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

#Preview {
    HomeView()
        .environmentObject(TranslateViewModel())
}
