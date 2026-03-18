import SwiftUI

struct LandingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "house.lodge.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.indigo)

            Text("Your house just woke up.")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            Text("KVNWEB for iPhone")
                .font(.headline)
                .foregroundStyle(.secondary)

            Link("Get on the list", destination: URL(string: "mailto:list@kvnltd.com?subject=Get%20on%20the%20list")!)
                .buttonStyle(.borderedProminent)

            Spacer()
            Text("Local-first chat, workbench, and tracker")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
        .padding()
        .accessibilityIdentifier("screen.home")
        .navigationTitle("KVNWEB")
    }
}
