//
//  ProcessResumeView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import SwiftUI

struct ProcessResumeView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment
    @State private var isShowingAlert = false

    let resumeContent: String

    private func viewTask() async {
        try? await Task.sleep(for: .seconds(1))
        creationEnvironment.resumeContent = resumeContent

        creationEnvironment.navPath.removeLast(1)
        creationEnvironment.navPath.append(.finalReview)
    }

    var body: some View {
        VStack {
            ProgressView()
            Text("Processing...")
        }
        .interactiveDismissDisabled()
        .navigationBarBackButtonHidden()
        .task(viewTask)
    }
}

#Preview {
    NavigationStack {
        ProcessResumeView(resumeContent: "my resume")
    }
}
