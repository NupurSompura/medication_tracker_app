//
//  StackLayout.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/23/26.
//

import SwiftUI

struct StackLayout: Layout {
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

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var x: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity
        for view in subviews {
            let width = view.sizeThatFits(.unspecified).width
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
