import SwiftUI

struct ContentView: View {
    @State private var isShowingWelcome = true

    var body: some View {
        NavigationSplitView {} detail: {}
            .sheet(isPresented: $isShowingWelcome) {
                NavigationView {
                    VStack {
                        Text("Welcome to\nCover Letter Helper")
                            .font(.title)
                            .multilineTextAlignment(.center)

                        VStack {
                            NavigationLink(
                                "Get Started",
                                destination: JobListingView()
                            )
                            .buttonStyle(.glassProminent)

                            Button("Browse") {
                                isShowingWelcome = false
                            }
                        }
                    }
                }
                .presentationDetents([.large])
            }
    }
}
