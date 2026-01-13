//
//  ToggleLayoutButton.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

struct ToggleLayoutButton: View {
    @Binding var layoutMode: LayoutMode

    var body: some View {
        Button {
            withAnimation {
                layoutMode = (layoutMode == .list) ? .grid : .list
            }
        } label: {
            Image(systemName: layoutMode == .list ? "square.grid.2x2" : "list.bullet")
        }
    }
}
