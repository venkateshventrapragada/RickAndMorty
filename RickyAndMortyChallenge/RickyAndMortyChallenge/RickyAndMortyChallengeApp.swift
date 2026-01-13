//
//  RickyAndMortyChallengeApp.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

@main
struct RickAndMortyChallengeApp: App {
    var body: some Scene {
        WindowGroup {
            CharactersListView(viewModel: CharacterListViewModel(repository: NetworkManger()))
        }
    }
}
