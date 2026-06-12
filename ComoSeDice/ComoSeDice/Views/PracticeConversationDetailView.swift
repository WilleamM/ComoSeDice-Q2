import SwiftUI

// read-only replay of a saved practice conversation
struct PracticeConversationDetailView: View {

    let conversation: PracticeConversation

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(conversation.messages) { bubble in
                    MessageBubbleView(bubble: bubble, dialect: conversation.dialect)
                }
            }
            .padding(.vertical, 12)
        }
        .navigationTitle("\(conversation.personaFlag) \(conversation.personaName)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
