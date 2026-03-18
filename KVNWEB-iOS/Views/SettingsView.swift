import SwiftUI

struct SettingsView: View {
    @State private var selectedModel = APIConfig.selectedModel
    @State private var coderModel = APIConfig.coderModel
    @State private var kvnAPIText = APIConfig.kvnAPIBaseURL.absoluteString
    @State private var aiAPIText = APIConfig.aiBaseURL.absoluteString
    @State private var userId = APIConfig.userId

    var body: some View {
        Form {
            Section("Profile") {
                TextField("User ID (email)", text: $userId)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                Button("Save User") { APIConfig.userId = userId }
            }

            Section("AI Models") {
                TextField("General model", text: $selectedModel)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                TextField("Coder model", text: $coderModel)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                Button("Save Models") {
                    APIConfig.selectedModel = selectedModel
                    APIConfig.coderModel = coderModel
                }
            }

            Section("KVNWEB API (Projects/Tracker)") {
                TextField("http://192.168.86.79:3001", text: $kvnAPIText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .keyboardType(.URL)
                Button("Save KVNWEB API") { APIConfig.setKVNAPIBaseURL(kvnAPIText) }
            }

            Section("Offline AI Endpoint") {
                TextField("http://192.168.86.79:12350", text: $aiAPIText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .keyboardType(.URL)
                Button("Save AI Endpoint") { APIConfig.setAIBaseURL(aiAPIText) }
            }
        }
        .accessibilityIdentifier("screen.settings")
        .navigationTitle("Settings")
    }
}
