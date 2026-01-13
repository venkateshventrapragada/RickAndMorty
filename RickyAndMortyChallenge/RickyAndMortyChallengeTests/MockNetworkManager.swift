//
//  MockRepository.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation
@testable import RickyAndMortyChallenge
import Combine

class MockNetworkManager: CharacterServiceProtocol {
    var shouldFail = false
    var mockCharacters: [Character] = []
    var errorToReturn: NetworkError?
    var delay: TimeInterval = 0
    var callCount: Int = 0
    
    func fetchCharacter(urlStr: String) -> AnyPublisher<RickyAndMortyChallenge.CharacterRoot, RickyAndMortyChallenge.NetworkError> {
        callCount += 1
        
        if let error = errorToReturn {
            return Fail(error: error)
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        if shouldFail {
            return Fail(error: NetworkError.statusCodeError(500))
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        return Just(CharacterRoot(results: mockCharacters))
            .setFailureType(to: NetworkError.self)
            .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func reset() {
        callCount = 0
        shouldFail = false
        errorToReturn = nil
        mockCharacters = []
        delay = 0
    }
}
