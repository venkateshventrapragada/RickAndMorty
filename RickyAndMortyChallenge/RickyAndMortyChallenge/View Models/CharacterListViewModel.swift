//
//  CharacterViewModel.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import Foundation
import Combine

@MainActor
@Observable
class CharacterListViewModel {
    var characters: [Character]?
    var errorMessage: String?
    var searchText: String = "" {
        didSet { debounceSearch() }
    }
    var isLoading: Bool = false
    
    let endPoint = "https://rickandmortyapi.com/api/character/"
    
    private let apiService: CharacterServiceProtocol
    private var debounceTask: Task<Void, Never>?
    private var searchCancellable: AnyCancellable?
    private var searchCache: [String: [Character]] = [:]

    init(repository: CharacterServiceProtocol) {
        self.apiService = repository
    }
    
    private func normalizedQuery(_ query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func debounceSearch() {
        debounceTask?.cancel()

        debounceTask = Task { @MainActor in
            do {
                try await Task.sleep(for: .milliseconds(500)) // 0.5s debounce
                await performSearch()
            } catch {
            }
        }
    }

    func performSearch() async {
        searchCancellable?.cancel()

        let queryRaw = searchText
        let query = normalizedQuery(queryRaw)
        guard !query.isEmpty else {
            self.characters = []
            self.errorMessage = nil
            return
        }

        if let cached = searchCache[query] {
            self.characters = cached
            self.errorMessage = nil
            self.isLoading = false
            return
        }

        isLoading = true
        errorMessage = nil
        
        var components = URLComponents(string: endPoint)
        components?.queryItems = [URLQueryItem(name: "name", value: query)]
        guard let urlStr = components?.url?.absoluteString else {
            self.errorMessage = "Invalid URL"
            self.isLoading = false
            return
        }
        
        searchCancellable = apiService.fetchCharacter(urlStr: urlStr)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                switch completion {
                case .finished:
                    self.isLoading = false
                case .failure(let error):
                    self.isLoading = false
                    self.handleNetworkError(error)
                }
            }, receiveValue: { [weak self] root in
                guard let self = self else { return }
                self.characters = root.results
                self.searchCache[query] = root.results
            })
    }
    
    private func handleNetworkError(_ error: NetworkError) {
        switch error {
        case .invalidURL:
            self.errorMessage = "Invalid URL"
        case .statusCodeError(let code):
            self.errorMessage = "Bad status code: \(code)"
        case .decodingFailed(let underlying):
            self.errorMessage = "Decoding failed: \(underlying.localizedDescription)"
        case .requestFailed(let underlying):
            self.errorMessage = "Request failed: \(underlying.localizedDescription)"
        default:
            self.errorMessage = "Other network error: \(error.localizedDescription)"
        }
    }
}
