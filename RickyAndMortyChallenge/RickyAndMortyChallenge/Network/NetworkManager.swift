//
//  NetworkManager.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation
import Combine

enum NetworkError: Error {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse
    case statusCodeError(Int)
    case decodingFailed(Error)
    case noData
}

protocol CharacterServiceProtocol {
    func fetchCharacter(urlStr: String) -> AnyPublisher<CharacterRoot, NetworkError>
}

class NetworkManger: CharacterServiceProtocol {
    private let client: NetworkClient

    init(client: NetworkClient = URLSessionNetworkClient()) {
        self.client = client
    }

    func fetchCharacter(urlStr: String) -> AnyPublisher<CharacterRoot, NetworkError> {
        guard let url = URL(string: urlStr) else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }

        let request = URLRequest(url: url)

        return client.dataPublisher(for: request)
            .mapError { NetworkError.requestFailed($0) }
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }
                guard 200..<300 ~= httpResponse.statusCode else {
                    throw NetworkError.statusCodeError(httpResponse.statusCode)
                }
                return data
            }
            .mapError { error in
                if let net = error as? NetworkError { return net }
                return NetworkError.requestFailed(error)
            }
            .decode(type: CharacterRoot.self, decoder: JSONDecoder())
            .mapError { error in NetworkError.decodingFailed(error) }
            .eraseToAnyPublisher()
    }
}
