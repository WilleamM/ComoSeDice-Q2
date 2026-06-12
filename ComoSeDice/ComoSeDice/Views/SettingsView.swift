import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var viewModel: TranslateViewModel

    // controls the clear history confirmation alert
    @State private var showClearConfirm = false

    var body: some View {

        VStack(spacing: 0) {

            // header
            VStack(spacing: 4) {
                Text("Settings")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                Text("Customize your experience")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 56)
            .padding(.bottom, 20)
            .background(polyGreen.ignoresSafeArea(edges: .top))

            // settings list
            List {

                // toggles section
                Section(header: Text("Translation Results")) {
                    Toggle("Show Tone Label", isOn: $settings.showTone)
                        .tint(polyGreen)

                    Toggle("Show Slang Variations", isOn: $settings.showSlangVariations)
                        .tint(polyGreen)

                    Toggle("Show Usage Example", isOn: $settings.showUsageExample)
                        .tint(polyGreen)

                    Toggle("Show Phrase Explanation", isOn: $settings.showExplanation)
                        .tint(polyGreen)
                }

                // practice mode section
                Section(header: Text("Practice Mode")) {
                    Toggle("Correct My Mistakes", isOn: $settings.correctMistakes)
                        .tint(polyGreen)
                }

                // danger zone section
                Section(header: Text("History")) {
                    Button(action: {
                        showClearConfirm = true
                    }) {
                        Text("Clear All History")
                            .foregroundColor(.red)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .ignoresSafeArea(edges: .top)
        // confirmation alert before wiping history
        .alert("Clear History?", isPresented: $showClearConfirm) {
            Button("Clear", role: .destructive) {
                viewModel.history = []
                History.save([])
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your saved translations.")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings())
        .environmentObject(TranslateViewModel())
}
