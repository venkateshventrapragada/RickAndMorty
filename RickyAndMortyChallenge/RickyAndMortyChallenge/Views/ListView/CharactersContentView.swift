//
//  CharactersContentView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

enum LayoutMode {
    case list
    case grid
}

struct CharactersContentView: View {
    let layoutMode: LayoutMode
    let characters: [Character]?

    var body: some View {
        Group {
            if let characters = characters, !characters.isEmpty {
                switch layoutMode {
                case .list:
                    List(characters, id: \.id) { character in
                        NavigationLink(destination: CharacterDetailView(viewModel: CharacterDetailViewModel(character: character))) {
                            CharacterRowView(character: character)
                        }
                    }
                    .listStyle(PlainListStyle())
                case .grid:
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(characters, id: \.id) { character in
                                NavigationLink(destination: CharacterDetailView(viewModel: CharacterDetailViewModel(character: character))) {
                                    CharacterGridItemView(character: character)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
    }
}
