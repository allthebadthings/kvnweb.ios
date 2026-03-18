import Foundation

struct Conversation: Identifiable {
    let id = UUID()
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

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: String
    let text: String
}

enum MockData {
    static let conversations: [Conversation] = [
        .init(title: "Local AI", subtitle: "Qwen + Coder", symbol: "cpu"),
    ]
}
