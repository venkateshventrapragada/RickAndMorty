//
//  CharacterRowView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

struct CharacterRowView: View {
    let character: Character

    var body: some View {
        HStack(spacing: 16) {
            CachedImageView(urlString: character.image, contentMode: .fill, placeholderHeight: 60)
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 5))

            VStack(alignment: .leading) {
                Text(character.name)
                    .font(.headline)
                Text(character.species)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(character.gender)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}


#Preview {
    CharacterRowView(character: Character(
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
