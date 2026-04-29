//
//  FontManager.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/24/26.
//

import Foundation
import SwiftUI
import Combine

// Central manager for app‑wide typography
// Stores the user’s preferred base font size and applies custom fonts
// to all navigation bar titles using UIKit appearance APIs.
class FontManager: ObservableObject {
    // Persisted font size used throughout the app
    @AppStorage("fontSize") var baseSize: Double = 17.0
    
    init() {
        // large titles
        let largeTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Quicksand-Bold", size: 34) ?? UIFont.boldSystemFont(ofSize: 34)
        ]
        
        // inline titles
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Quicksand-SemiBold", size: 17) ?? UIFont.systemFont(ofSize: 17)
        ]
        
        // Apply to all UINavigationBars in the app
        UINavigationBar.appearance().largeTitleTextAttributes = largeTitleAttributes
        UINavigationBar.appearance().titleTextAttributes = titleAttributes
    }
}

// AppFont Modifier
// A reusable SwiftUI ViewModifier that applies the correct font
// based on weight and the user’s chosen base size.
struct AppFont: ViewModifier {
    @EnvironmentObject var fontManager: FontManager
    var weight: Font.Weight = .regular
    
    // Maps SwiftUI Font.Weight, actual Quicksand font file
    private var fontName: String {
        switch weight {
        case .bold: return "Quicksand-Bold"
        case .semibold: return "Quicksand-SemiBold"
        case .light: return "Quicksand-Light"
        case .medium: return "Quicksand-Medium"
        default: return "Quicksand-Regular"
        }
    }

    func body(content: Content) -> some View {
        // Apply custom font with dynamic base size
        content.font(.custom(fontName, size: fontManager.baseSize))
    }
}

// Convenience wrapper so you can write `.appFont()` anywhere in the UI
extension View {
    func appFont(weight: Font.Weight = .regular) -> some View {
        self.modifier(AppFont(weight: weight))
    }
}
