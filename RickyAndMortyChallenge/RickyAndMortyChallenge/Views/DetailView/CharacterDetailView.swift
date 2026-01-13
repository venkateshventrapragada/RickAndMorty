//
//  CharacterDetailView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//


import SwiftUI

struct CharacterDetailView: View {
    let viewModel: CharacterDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CachedImageView(urlString: viewModel.imageURL, contentMode: .fill, placeholderHeight: 300)
                    .frame(maxWidth: .infinity, maxHeight: 300)
                    .clipped()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Species: \(viewModel.species)")
                    Text("Status: \(viewModel.status)")
                    Text("Gender: \(viewModel.gender)")

                    if !viewModel.type.isEmpty {
                        Text("Type: \(viewModel.type)")
                    }

                    Text("Created: \(viewModel.dateString)")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle(viewModel.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if let url = viewModel.shareURL {
                    ShareLink(item: url) {
                        Image(systemName: "square.and.arrow.up")
                            .accessibilityLabel("Share character")
                    }
                }
            }
        }
    }
}

#Preview {
    let character = Character(
        id: 1,
        name: "Venky",
        image: "",
        species: "Human",
        status: "Alive",
        gender: "Male",
        origin: CharacterOrigin(name: "Marse", url: "https://rickandmortyapi.com/api/character/avatar/3.jpeg"),
        type: "",
        created: "2024-09-10T15:34:59.124Z"
    )
    return CharacterDetailView(viewModel: CharacterDetailViewModel(character: character))
}
