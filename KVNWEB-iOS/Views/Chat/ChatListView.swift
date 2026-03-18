import SwiftUI
import UIKit

struct ChatListView: View {
    @State private var threadMessages: [String: [ChatMessage]]

    init() {
        _threadMessages = State(initialValue: ChatHistoryStore.load())
    }

    var body: some View {
        List(MockData.conversations) { convo in
            NavigationLink {
                ChatDetailView(conversation: convo, messages: messagesBinding(for: convo))
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: convo.symbol)
                        .font(.title3)
                        .foregroundStyle(.indigo)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(convo.title).font(.headline)
                        Text(convo.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .accessibilityIdentifier("screen.chat")
        .navigationTitle("Messages")
    }

    private func messagesBinding(for conversation: Conversation) -> Binding<[ChatMessage]> {
        Binding(
            get: {
                threadMessages[conversation.id] ?? [
                    .init(role: "assistant", text: "Connected. Send a message to your local model.")
                ]
            },
            set: {
                threadMessages[conversation.id] = $0
                ChatHistoryStore.save($0, for: conversation.id)
            }
        )
    }
}

struct ChatDetailView: View {
    let conversation: Conversation
    @Binding var messages: [ChatMessage]

    @State private var draft = ""
    @State private var useCoderModel = false
    @State private var sending = false
    @State private var errorText = ""
    @State private var lastFailedPrompt = ""
    @State private var lastSentFingerprint = ""
    @State private var lastSentAt = Date.distantPast

    private var activeModel: String {
        useCoderModel ? APIConfig.coderModel : APIConfig.selectedModel
    }

    var body: some View {
        VStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(useCoderModel ? .orange : .indigo)
                    .frame(width: 8, height: 8)
                Text(activeModel)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 4)

            Toggle(isOn: $useCoderModel) {
                Text(useCoderModel ? "Coder model" : "General model")
                    .font(.caption)
            }
            .padding(.horizontal)
            .disabled(sending)

            if !errorText.isEmpty {
                HStack(spacing: 10) {
                    Text(errorText)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .lineLimit(2)
                    Spacer()
                    if !lastFailedPrompt.isEmpty {
                        Button("Retry") {
                            Task { await send(promptOverride: lastFailedPrompt) }
                        }
                        .font(.caption.weight(.semibold))
                    }
                }
                .padding(.horizontal)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(messages) { msg in
                        Text(msg.text)
                            .padding(10)
                            .background(msg.role == "user" ? .indigo.opacity(0.2) : .gray.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                            .frame(maxWidth: .infinity, alignment: msg.role == "user" ? .trailing : .leading)
                            .contextMenu {
                                if msg.role == "assistant" {
                                    Button("Copy Response") { UIPasteboard.general.string = msg.text }
                                }
                            }
                    }
                    if sending {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Thinking...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 6)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }

            HStack {
                TextField("Type a message...", text: $draft)
                    .accessibilityIdentifier("chat.input")
                    .textFieldStyle(.roundedBorder)
                    .disabled(sending)
                Button {
                    Task { await send() }
                } label: {
                    Image(systemName: sending ? "hourglass" : "arrow.up.circle.fill").font(.title2)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sending)
            }
            .padding()
        }
        .navigationTitle(conversation.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func send(promptOverride: String? = nil) async {
        guard !sending else { return }

        let text = (promptOverride ?? draft).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let fingerprint = "\(activeModel)|\(text)"
        if fingerprint == lastSentFingerprint, Date().timeIntervalSince(lastSentAt) < 1.5 {
            return
        }

        if promptOverride == nil {
            draft = ""
        }
        errorText = ""
        sending = true
        lastSentFingerprint = fingerprint
        lastSentAt = Date()
        messages.append(.init(role: "user", text: text))

        do {
            let response = try await requestChatReply(history: messages)
            messages.append(.init(role: "assistant", text: response))
            lastFailedPrompt = ""
        } catch {
            lastFailedPrompt = text
            errorText = "Send failed: \(error.localizedDescription)"
            if promptOverride == nil {
                draft = text
            }
        }

        sending = false
    }

    private func requestChatReply(history: [ChatMessage]) async throws -> String {
        var url = APIConfig.aiBaseURL
        if !url.path.hasSuffix("/v1/chat/completions") {
            url.append(path: "v1/chat/completions")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payloadHistory = history.suffix(10).map { msg in
            ["role": msg.role == "assistant" ? "assistant" : "user", "content": msg.text]
        }

        let body: [String: Any] = [
            "model": activeModel,
            "messages": [["role": "system", "content": "You are Kevin's local assistant. Keep replies direct and practical."]] + payloadHistory,
            "temperature": 0.6
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        try APITransport.validate(response: response, data: data, fallbackMessage: "Model server request failed.", endpoint: "/v1/chat/completions")

        struct CompletionResponse: Codable {
            struct Choice: Codable {
                struct Message: Codable { let content: String }
                let message: Message
            }
            let choices: [Choice]
        }

        let decoded = try JSONDecoder().decode(CompletionResponse.self, from: data)
        return decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? "No response text"
    }
}

private enum ChatHistoryStore {
    private static let key = "kvn.chat.threadMessages"

    static func load() -> [String: [ChatMessage]] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [:] }
        return (try? JSONDecoder().decode([String: [ChatMessage]].self, from: data)) ?? [:]
    }

    static func save(_ messages: [ChatMessage], for conversationID: String) {
        var allMessages = load()
        allMessages[conversationID] = messages
        guard let data = try? JSONEncoder().encode(allMessages) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
