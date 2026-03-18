import SwiftUI

struct PlaygroundView: View {
    var body: some View {
        List {
            NavigationLink("Menus") {
                playgroundCard(title: "Menus", subtitle: "Archived menu/overlay experiments")
            }
            NavigationLink("Buttons") {
                playgroundCard(title: "Buttons", subtitle: "Button interaction lab")
            }
            NavigationLink("Backgrounds") {
                playgroundCard(title: "Backgrounds", subtitle: "Animated visual experiments")
            }
        }
        .navigationTitle("Playground")
    }

    @ViewBuilder
    private func playgroundCard(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title2.bold())
            Text(subtitle).foregroundStyle(.secondary)
            RoundedRectangle(cornerRadius: 14)
                .fill(.indigo.opacity(0.15))
                .frame(height: 120)
                .overlay(Text("Preview").foregroundStyle(.indigo))
        }
        .padding(.vertical, 8)
        .navigationTitle(title)
    }
}
