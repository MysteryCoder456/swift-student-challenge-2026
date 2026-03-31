//
//  ReviewSkillsView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/17/26.
//

import SwiftUI

struct ReviewSkillsView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    @State var skills: [Requirement]

    var body: some View {
        List {
            Section {
                ForEach(Array(skills.enumerated()), id: \.offset) { i, skill in
                    TextField(
                        "Skill",
                        text: Binding {
                            skill.description
                        } set: {
                            skills[i].description = $0
                        }
                    )
                }
            } header: {
                Text(
                    "These are some skills extracted from the job listing. Feel free to edit these. We're going to match these up with your own experiences and skills."
                )
            }
        }
        .navigationTitle("Review Job Skills")
        .toolbar {
            Button("Next") {
                creationEnvironment.jobListingRequirements = skills
                creationEnvironment.navPath.append(.resume)
            }
            .buttonStyle(.glassProminent)
            .disabled(skills.isEmpty)
        }
    }
}

#Preview {
    NavigationStack {
        ReviewSkillsView(skills: [
            Requirement(description: "Develop and maintain performant software", priority: .high),
            Requirement(description: "Interact with multi-disciplinary teams", priority: .medium),
            Requirement(
                description:
                "Be able to effectively communicate and explain technical decisions to non-technical staff",
                priority: .medium
            ),
        ])
    }
}
