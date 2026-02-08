//
//  ProcessListingView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/10/26.
//

import FoundationModels
import SwiftUI

@Generable
struct JobSkillsResponse {
    @Guide(description: "Follow the format: Company Name - Position")
    let name: String

    @Guide(
        description: "The list of required skills and experiences sorted from highest priority to lowest. Should be empty if the given input is not a job description.",
        .maximumCount(10)
    )
    let list: [Requirement]
}

struct ProcessListingView: View {
    private static let modelInstructions = "You are an expert career advisor who is given a job description. Provide the user with a list of skills and experiences required to succeed in this job. If the given input does not look like a job description, return an empty list."

    @EnvironmentObject private var creationEnvironment: CreationEnvironment
    @State private var isShowingAlert = false

    let jobListingContent: String

    private func viewTask() async {
        creationEnvironment.jobListingContent = jobListingContent

        do {
            let skills = try await extractJobSkills()
            guard !skills.list.isEmpty else {
                isShowingAlert = true
                return
            }

            creationEnvironment.newDocName = skills.name

            debugPrint(skills)
            creationEnvironment.navPath.removeLast()
            creationEnvironment.navPath.append(.reviewJobSkills(jobSkills: skills.list))
        } catch {
            print(error)
            creationEnvironment.navPath.removeLast()
        }
    }

    private func extractJobSkills() async throws -> JobSkillsResponse {
        switch SystemLanguageModel.default.availability {
        case .available:
            print("LM available")
        case let .unavailable(cause):
            print("LM unavailable: \(cause)")
        }

        let session = LanguageModelSession(instructions: Self.modelInstructions)
        let response = try await session.respond(
            to: jobListingContent,
            generating: JobSkillsResponse.self,
            options: .init(temperature: 0.3)
        )
        return response.content
    }

    var body: some View {
        VStack {
            ProgressView()
            Text("Processing...")
        }
        .interactiveDismissDisabled()
        .navigationBarBackButtonHidden()
        .alert("Oops...", isPresented: $isShowingAlert) {
            Button("Try Again") {
                Task { await viewTask() }
            }
            Button("OK", role: .close) {
                creationEnvironment.navPath.removeLast()
            }
        } message: {
            Text("The given text does not appear to be a job description. Please only enter job descriptions.")
        }
        .task(viewTask)
    }
}

#Preview {
    let content = """
    Backend Software Developer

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
