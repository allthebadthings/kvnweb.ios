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
