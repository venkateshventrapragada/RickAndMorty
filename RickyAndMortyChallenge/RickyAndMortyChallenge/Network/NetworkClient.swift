//
//  NetworkClient.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation
import Combine

protocol NetworkClient {
    func dataPublisher(for request: URLRequest) -> AnyPublisher<(data: Data, response: URLResponse), URLError>
}

struct URLSessionNetworkClient: NetworkClient {
    func dataPublisher(for request: URLRequest) -> AnyPublisher<(data: Data, response: URLResponse), URLError> {
        URLSession.shared.dataTaskPublisher(for: request)
            .map { ($0.data, $0.response) }
            .eraseToAnyPublisher()
    }
}
