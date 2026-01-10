//
//  JobListingView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/10/26.
//

import SwiftUI

struct JobListingView: View {
    @State private var jobListingContent: AttributedString = ""

    var body: some View {
        VStack(alignment: .leading) {
            Text("Copy and paste the job description here.")
                .foregroundStyle(.secondary)

            TextEditor(text: $jobListingContent)
                .clipShape(.rect(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.clear)
                        .stroke(.secondary)
                )
        }
        .navigationTitle("Job Listing")
        .toolbar {
            NavigationLink(
                "Next",
                value: CreationDestination.processJobListing(listingContent: jobListingContent)
            )
            .buttonStyle(.glassProminent)
        }
        .padding([.horizontal, .bottom])
    }
}

#Preview {
    NavigationStack {
        JobListingView()
    }
}
