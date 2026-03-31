//
//  AnalysisOverlay.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 2/14/26.
//

import SwiftUI

struct AnalysisOverlay: View {
    private let analysis: CoverageAnalysis
    private let listIndex: Int
    @Binding private var isShowingAnalysisSheet: Bool

    init(_ analysis: CoverageAnalysis, listIndex: Int, isShowingAnalysisSheet: Binding<Bool>) {
        self.analysis = analysis
        self.listIndex = listIndex
        _isShowingAnalysisSheet = isShowingAnalysisSheet
    }

    var body: some View {
        Menu {
            Button("\(listIndex + 1). \(analysis.justification)") {
                isShowingAnalysisSheet = true
            }
        } label: {
            analysis.coverageLevel.label
                .font(.system(size: 12))
                .labelStyle(.iconOnly)
                .bold()
//                .padding(2)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
    }
}

#Preview {
    @Previewable @State var isShowingSheet = false

    VStack {
        HStack(spacing: 32) {
            AnalysisOverlay(.init(
                coverageLevel: .explicit,
                justification: "Perfectly captures the spirit.",
                location: 4
            ), listIndex: 1, isShowingAnalysisSheet: $isShowingSheet)
            AnalysisOverlay(.init(
                coverageLevel: .implicit,
                justification: "Almost there.",
                location: 6
            ), listIndex: 2, isShowingAnalysisSheet: $isShowingSheet)
            AnalysisOverlay(.init(
                coverageLevel: .notAddressed,
                justification: "Nuh uh.",
                location: 7
            ), listIndex: 3, isShowingAnalysisSheet: $isShowingSheet)
        }

        Text("Reference Text")
    }
    .sheet(isPresented: $isShowingSheet) {
        Text("Details")
    }
}
