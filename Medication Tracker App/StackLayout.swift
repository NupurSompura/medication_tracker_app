//
//  StackLayout.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/23/26.
//

import SwiftUI

// A custom wrapping layout similar to an HStack that automatically moves items to next line that do not fit
// Used in tag chips, type labels, schedule times
struct StackLayout: Layout {
    // Horizontal + vertical spacing between items
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        return rows.reduce(CGSize.zero) { result, row in
            CGSize(
                width: max(result.width, row.map { $0.sizeThatFits(.unspecified).width }.reduce(0, +)),
                height: result.height + (row.first?.sizeThatFits(.unspecified).height ?? 0) + spacing
            )
        }
    }
    
    // Places each row centered horizontally, stacking rows vertically
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        
        for row in computeRows(proposal: proposal, subviews: subviews) {
            let sizes = row.map { $0.sizeThatFits(.unspecified) }
            let totalWidth = sizes.map { $0.width }.reduce(0, +)
            let totalSpacing = CGFloat(max(0, row.count - 1)) * spacing
            let rowWidth = totalWidth + totalSpacing
            
            // Center the row
            let xOffset = max(0, (bounds.width - rowWidth) / 2)
            var x = bounds.minX + xOffset
            
            let rowHeight = sizes.map { $0.height }.max() ?? 0
            
            for (index, view) in row.enumerated() {
                let size = sizes[index]
                view.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += size.width + spacing
            }
            
            y += rowHeight + spacing
        }
    }

    // Breaks subviews into rows based on available width
    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var x: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity
        for view in subviews {
            let width = view.sizeThatFits(.unspecified).width
            // If adding this view exceeds the row width, start a new row
            if x + width > maxWidth, !rows[rows.endIndex - 1].isEmpty {
                rows.append([])
                x = 0
            }
            rows[rows.endIndex - 1].append(view)
            x += width + spacing
        }
        return rows
    }
}
