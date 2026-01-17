//
//  ReviewSkillsView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/17/26.
//

import SwiftUI

struct ReviewSkillsView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    @State var skills: [String]

    var body: some View {
        List {
            Section {
                ForEach(Array(skills.enumerated()), id: \.offset) { i, skill in
                    TextField("Skill", text: Binding(get: { skill }, set: { skills[i] = $0 }))
                }
            } header: {
                Text("These are some skills extracted from the job listing. Feel free to edit these. We're going to match these up with your own experiences and skills.")
            }
        }
        .navigationTitle("Review Job Skills")
        .toolbar {
            Button("Next") {
                creationEnvironment.jobListingSkills = skills
                creationEnvironment.navPath.append(.resume)
            }
            .buttonStyle(.glassProminent)
            .disabled(skills.isEmpty)
        }
    }
}

#Preview {
    NavigationStack {
        ReviewSkillsView(skills: ["Develop and maintain performant software", "Interact with multi-disciplinary teams", "Be able to effectively communicate and explain technical decisions to non-technical staff"])
    }
}
