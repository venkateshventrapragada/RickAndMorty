//
//  Character.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation

struct CharacterRoot: Codable {
    let results: [Character]
}

struct Character: Codable, Identifiable {
    let id: Int
    let name: String
    let image: String
    let species: String
    let status: String
    let gender: String
    let origin: CharacterOrigin
    let type: String
    let created: String
}

struct CharacterOrigin: Codable {
    let name: String
    let url: String
}
