//
//  ProcessListingView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/10/26.
//

import FoundationModels
import SwiftUI

struct ProcessListingView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    let jobListingContent: AttributedString

    private func extractJobSkills() async -> [String]? {
        // TODO:
        try? await Task.sleep(for: .seconds(1))
        return []
    }

    var body: some View {
        VStack {
            ProgressView()
            Text("Processing...")
        }
        .interactiveDismissDisabled()
        .navigationBarBackButtonHidden()
        .task {
            creationEnvironment.jobListingContent = jobListingContent

            if let skills = await extractJobSkills() {
                creationEnvironment.navPath.removeLast()
                creationEnvironment.navPath.append(.reviewJobSkills(jobSkills: skills))
            } else {
                creationEnvironment.navPath.removeLast()
            }
        }
    }
}

#Preview {
    let content: AttributedString = """
    # Backend Software Developer

    You’ll build and maintain backend systems that are fast, reliable, and boring in the best way. If your instinct is to ask “what breaks at scale?” before writing code, this role is for you.

    What you’ll do:

    - Design and implement backend services and APIs
    - Work with databases, queues, and caches
    - Improve performance, reliability, and observability
    - Review code, challenge assumptions, ship incrementally

    What we’re looking for:

    - Strong fundamentals in data structures, networking, and systems
    - Experience with at least one backend language, e.g., Python, Go, Java, Rust
    - Comfort with SQL and basic infrastructure concepts
    - Preference for simple solutions over clever ones

    Nice to have:

    - Experience with distributed systems or high-traffic services
    - Familiarity with Docker and cloud platforms

    Why this role:

    - Real ownership, minimal bureaucracy
    - Problems that require thinking, not just wiring frameworks
    - Small team, high standards, direct impact
    """

    NavigationStack {
        ProcessListingView(jobListingContent: content)
    }
}
