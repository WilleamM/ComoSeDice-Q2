import SwiftUI

// shows all saved practice conversations
struct PracticeHistoryView: View {

    @ObservedObject var session: PracticeSession

    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            Group {
                if session.savedConversations.isEmpty {
                    VStack(spacing: 8) {
                        Spacer()
                        Text("No saved conversations yet.")
                            .foregroundColor(.gray)
                        Text("Start practicing and your chats will show up here.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(session.savedConversations) { conversation in
                            NavigationLink(destination: PracticeConversationDetailView(conversation: conversation)) {
                                VStack(alignment: .leading, spacing: 6) {

                                    // persona + dialect
                                    HStack {
                                        Text("\(conversation.personaFlag) \(conversation.personaName)")
                                            .font(.headline)
                                        Spacer()
                                        Text(conversation.dialect + " Spanish")
                                            .font(.caption)
                                            .foregroundColor(polyGreen)
                                    }

                                    // preview of first user message
                                    Text(conversation.preview)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .lineLimit(1)

                                    // message count + date
                                    HStack {
                                        Text("\(conversation.messages.count) messages")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text(conversation.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { indexSet in
                            session.savedConversations.remove(atOffsets: indexSet)
                            PracticeHistory.save(session.savedConversations)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Past Conversations")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // only show clear button if there's something to clear
                if !session.savedConversations.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear All") {
                            showClearConfirm = true
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .alert("Clear All Conversations?", isPresented: $showClearConfirm) {
                Button("Clear", role: .destructive) {
                    session.savedConversations = []
                    PracticeHistory.save([])
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all your saved practice conversations.")
            }
        }
    }
}
