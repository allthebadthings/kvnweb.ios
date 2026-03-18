import Foundation

enum APIConfig {
    private static let kvnAPIKey = "kvn.apiBaseURL"
    private static let aiAPIKey = "kvn.aiBaseURL"
    private static let modelKey = "kvn.aiModel"
    private static let coderModelKey = "kvn.coderModel"
    private static let userIdKey = "kvn.userId"

    static var kvnAPIBaseURL: URL {
        URL(string: UserDefaults.standard.string(forKey: kvnAPIKey) ?? "http://192.168.86.79:3001")
        ?? URL(string: "http://192.168.86.79:3001")!
    }

    static var aiBaseURL: URL {
        URL(string: UserDefaults.standard.string(forKey: aiAPIKey) ?? "http://192.168.86.79:12350")
        ?? URL(string: "http://192.168.86.79:12350")!
    }

    static var selectedModel: String {
        get { UserDefaults.standard.string(forKey: modelKey) ?? "qwen/qwen3.5-35b-a3b" }
        set { UserDefaults.standard.set(newValue, forKey: modelKey) }
    }

    static var coderModel: String {
        get { UserDefaults.standard.string(forKey: coderModelKey) ?? "codegemma-7b-it" }
        set { UserDefaults.standard.set(newValue, forKey: coderModelKey) }
    }

    static var userId: String {
        get { UserDefaults.standard.string(forKey: userIdKey) ?? "kder.smith@gmail.com" }
        set { UserDefaults.standard.set(newValue, forKey: userIdKey) }
    }

    static func setKVNAPIBaseURL(_ raw: String) {
        UserDefaults.standard.set(raw.trimmingCharacters(in: .whitespacesAndNewlines), forKey: kvnAPIKey)
    }

    static func setAIBaseURL(_ raw: String) {
        UserDefaults.standard.set(raw.trimmingCharacters(in: .whitespacesAndNewlines), forKey: aiAPIKey)
    }
}

struct APIError: LocalizedError {
    let statusCode: Int?
    let message: String
    let endpoint: String?

    var errorDescription: String? {
        let base = statusCode.map { "\(message) (HTTP \($0))" } ?? message
        guard let endpoint, !endpoint.isEmpty else { return base }
        return "\(base) [\(endpoint)]"
    }
}

enum APITransport {
    static func validate(response: URLResponse, data: Data, fallbackMessage: String, endpoint: String? = nil) throws {
        guard let http = response as? HTTPURLResponse else {
            throw APIError(statusCode: nil, message: fallbackMessage, endpoint: endpoint)
        }
        guard (200...299).contains(http.statusCode) else {
            let message = decodeMessage(from: data) ?? fallbackMessage
            throw APIError(statusCode: http.statusCode, message: message, endpoint: endpoint)
        }
    }

    private static func decodeMessage(from data: Data) -> String? {
        guard !data.isEmpty else { return nil }

        if let object = try? JSONSerialization.jsonObject(with: data), let dict = object as? [String: Any] {
            for key in ["message", "error", "detail", "title"] {
                if let value = extractText(from: dict[key]) { return value }
            }
            if let errors = dict["errors"] {
                return extractText(from: errors)
            }
        }

        if let raw = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            return String(raw.prefix(220))
        }
        return nil
    }

    private static func extractText(from value: Any?) -> String? {
        switch value {
        case let text as String:
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        case let list as [String]:
            let joined = list.joined(separator: ", ").trimmingCharacters(in: .whitespacesAndNewlines)
            return joined.isEmpty ? nil : joined
        case let dict as [String: Any]:
            if let nested = extractText(from: dict["message"]) { return nested }
            if let nested = extractText(from: dict["detail"]) { return nested }
            if let nested = extractText(from: dict["error"]) { return nested }
            if let nested = extractText(from: dict["title"]) { return nested }
            return nil
        default:
            return nil
        }
    }
}
