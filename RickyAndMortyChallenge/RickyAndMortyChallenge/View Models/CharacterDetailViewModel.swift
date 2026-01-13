//
//  CharacterDetailViewModel.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation

final class CharacterDetailViewModel {
    private let character: Character

    init(character: Character) {
        self.character = character
    }
    var status: String { character.status }
    var name: String { character.name }
    var imageURL: String { character.image }
    var gender: String { character.gender }
    var species: String { character.species }
    var type: String { character.type }
    
    var dateString: String {
        guard !character.created.isEmpty else { return character.created }
        let isoWithFractional = ISO8601DateFormatter()
        isoWithFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = isoWithFractional.date(from: character.created)
        if date == nil {
            let isoWithoutFractional = ISO8601DateFormatter()
            isoWithoutFractional.formatOptions = [.withInternetDateTime]
            date = isoWithoutFractional.date(from: character.created)
        }
        
        guard let date = date else { return character.created }
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: date)
    }

    var shareURL: URL? {
        return URL(string: character.image)
    }
}
