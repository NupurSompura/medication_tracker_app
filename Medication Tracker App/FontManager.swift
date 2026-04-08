//
//  FontManager.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/24/26.
//

import Foundation
import SwiftUI
import Combine

class FontManager: ObservableObject {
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
        
        UINavigationBar.appearance().largeTitleTextAttributes = largeTitleAttributes
        UINavigationBar.appearance().titleTextAttributes = titleAttributes
    }
}

struct AppFont: ViewModifier {
    @EnvironmentObject var fontManager: FontManager
    var weight: Font.Weight = .regular
    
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
        content.font(.custom(fontName, size: fontManager.baseSize))
    }
}

extension View {
    func appFont(weight: Font.Weight = .regular) -> some View {
        self.modifier(AppFont(weight: weight))
    }
}
