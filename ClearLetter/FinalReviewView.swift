//
//  FinalReviewView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import SwiftData
import SwiftUI

struct FinalReviewView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    private func begin() {
        let newDoc = Document(
            name: creationEnvironment.newDocName,
            jobListingContent: creationEnvironment.jobListingContent,
            jobListingRequirements: creationEnvironment.jobListingRequirements,
            resumeContent: creationEnvironment.resumeContent,
            writingSuggestions: creationEnvironment.writingSuggestions
        )
        context.insert(newDoc)

        creationEnvironment.navPath.removeAll()
        creationEnvironment.isShowingWelcome = false
    }

    var body: some View {
        VStack(spacing: 24) {
            VStack {
                Text("Everything's in place!")
                    .font(.title)

                Text("Let's start drafting your cover letter.")
                    .foregroundStyle(.secondary)
            }

            Button("Begin Drafting", action: begin)
                .buttonStyle(.glassProminent)
        }
    }
}

#Preview {
    NavigationStack {
        FinalReviewView()
    }
}
