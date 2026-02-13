//
//  File.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 2/13/26.
//

import Foundation
import SwiftUI

public struct LayoutMeasuringRenderer: TextRenderer {
    let onMeasured: ([CGRect]) -> Void

    public func draw(layout: Text.Layout, in ctx: inout GraphicsContext) {
        // Draw everything as is
        for line in layout {
            ctx.draw(line)
        }

        // Make measurements after drawing
        let rects = layout.filter { line in
            line.typographicBounds.width > 0
        }.map { line in
            return line.typographicBounds.rect
        }

        onMeasured(rects)
    }
}
