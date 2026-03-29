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
}

struct AppFont: ViewModifier {
    @EnvironmentObject var fontManager: FontManager
    var weight: Font.Weight = .regular

    func body(content: Content) -> some View {
        content.font(.system(size: fontManager.baseSize, weight: weight))
    }
}

extension View {
    func appFont(weight: Font.Weight = .regular) -> some View {
        self.modifier(AppFont(weight: weight))
    }
}
