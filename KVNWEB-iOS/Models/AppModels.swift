import Foundation

struct Conversation: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
}

struct TodoItem: Identifiable, Codable {
    let id: String
    let text: String
    let column: String
    let currentStatus: String?
    let completed: Bool
}

struct ProjectListResponse: Codable {
    let projects: [ProjectSummary]
}

struct ProjectSummary: Identifiable, Codable {
    var id: String { name }
    let name: String
    let files: [String]
}

struct ProjectFileResponse: Codable {
    let project: String
    let file: String
    let content: String
}

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: String
    let role: String
    let text: String

    init(id: String = UUID().uuidString, role: String, text: String) {
        self.id = id
        self.role = role
        self.text = text
    }
}

enum MockData {
    static let conversations: [Conversation] = [
        .init(id: "local-ai", title: "Local AI", subtitle: "Qwen + Coder", symbol: "cpu"),
    ]
}
