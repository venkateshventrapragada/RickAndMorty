//
//  CharacterGridItemView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

struct CharacterGridItemView: View {
    let character: Character

    var body: some View {
        VStack {
            CachedImageView(urlString: character.image, contentMode: .fill, placeholderHeight: 120)
                .frame(height: 120)
                .clipped()
                .cornerRadius(8)

            Text(character.name)
                .font(.headline)
                .lineLimit(1)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
    }
}


#Preview {
    CharacterGridItemView(character: Character(
        id: 1,
        name: "Venky",
        image: "",
        species: "Human",
        status: "Alive",
        gender: "Male",
        origin: CharacterOrigin(name: "Marse", url: "https://rickandmortyapi.com/api/character/avatar/3.jpeg"),
        type: "",
        created: "2024-09-10T15:34:59.124Z"
    ))
}
