//
//  CharacterViewModelTests.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import XCTest
import Combine
@testable import RickyAndMortyChallenge

class CharacterListViewModelTests: XCTestCase {
    
    // MARK: - Helper Methods
    
    func createTestCharacter(id: Int, name: String) -> Character {
        Character(
            id: id,
            name: name,
            image: "",
            species: "Human",
            status: "Alive",
            gender: "Male",
            origin: CharacterOrigin(name: "Earth", url: ""),
            type: "",
            created: "2024-09-10T15:34:59.124Z"
        )
    }
        
    @MainActor
    func testViewModelLoadsCharactersSuccessfully() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Venky")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Venky"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Venky")
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesEmptyResults() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = []
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "NonExistentCharacter"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 0)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesMultipleCharacters() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [
            createTestCharacter(id: 1, name: "Rick"),
            createTestCharacter(id: 2, name: "Morty"),
            createTestCharacter(id: 3, name: "Summer")
        ]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Human"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 3)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
        
    @MainActor
    func testViewModelHandlesStatusCodeError500() async {
        let mockRepo = MockNetworkManager()
        mockRepo.shouldFail = true
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 500")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.characters)
    }
    
    @MainActor
    func testViewModelHandlesStatusCodeError404() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .statusCodeError(404)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 404")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesStatusCodeError400() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .statusCodeError(400)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 400")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesStatusCodeError401() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .statusCodeError(401)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 401")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesStatusCodeError403() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .statusCodeError(403)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 403")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesStatusCodeError503() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .statusCodeError(503)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Bad status code: 503")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesInvalidURLError() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .invalidURL
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.errorMessage, "Invalid URL")
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesRequestFailedError() async {
        let mockRepo = MockNetworkManager()
        let testError = NSError(domain: "TestError", code: -1001, userInfo: [NSLocalizedDescriptionKey: "Request timeout"])
        mockRepo.errorToReturn = .requestFailed(testError)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertTrue(viewModel.errorMessage?.contains("Request failed") ?? false)
        XCTAssertTrue(viewModel.errorMessage?.contains("Request timeout") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesDecodingFailedError() async {
        let mockRepo = MockNetworkManager()
        let testError = NSError(domain: "TestError", code: -1002, userInfo: [NSLocalizedDescriptionKey: "Decoding error"])
        mockRepo.errorToReturn = .decodingFailed(testError)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertTrue(viewModel.errorMessage?.contains("Decoding failed") ?? false)
        XCTAssertTrue(viewModel.errorMessage?.contains("Decoding error") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesInvalidResponseError() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .invalidResponse
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.errorMessage?.contains("network error") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesNoDataError() async {
        let mockRepo = MockNetworkManager()
        mockRepo.errorToReturn = .noData
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.errorMessage?.contains("network error") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesNetworkTimeout() async {
        let mockRepo = MockNetworkManager()
        let timeoutError = URLError(.timedOut)
        mockRepo.errorToReturn = .requestFailed(timeoutError)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertTrue(viewModel.errorMessage?.contains("Request failed") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesNetworkConnectionError() async {
        let mockRepo = MockNetworkManager()
        let connectionError = URLError(.notConnectedToInternet)
        mockRepo.errorToReturn = .requestFailed(connectionError)
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertTrue(viewModel.errorMessage?.contains("Request failed") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
        
    @MainActor
    func testViewModelHandlesEmptySearchQuery() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = ""
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 0)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesWhitespaceOnlyQuery() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "   "
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 0)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesNewlineOnlyQuery() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "\n\n"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 0)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesTabOnlyQuery() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "\t\t"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 0)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    @MainActor
    func testViewModelNormalizesSearchQueryCase() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "RICK"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Rick")
    }
    
    @MainActor
    func testViewModelNormalizesSearchQueryWhitespace() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "  rick  "
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Rick")
    }
    
    @MainActor
    func testViewModelHandlesSpecialCharactersInQuery() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "rick@#$%"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertNotNil(viewModel.characters)
    }
    
    @MainActor
    func testViewModelHandlesVeryLongSearchQuery() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)

        let longQuery = String(repeating: "a", count: 1000)
        viewModel.searchText = longQuery
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertNotNil(viewModel.characters)
    }
        
    @MainActor
    func testViewModelCachesSearchResults() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "rick"
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        let firstCallCount = mockRepo.callCount
        XCTAssertEqual(viewModel.characters?.count, 1)
        mockRepo.mockCharacters = []
        viewModel.searchText = "RICK"
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Rick")
    }
    
    @MainActor
    func testViewModelCachesDifferentQueriesSeparately() async {
        let mockRepo = MockNetworkManager()
        let viewModel = CharacterListViewModel(repository: mockRepo)
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        viewModel.searchText = "rick"
        try? await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Rick")
        mockRepo.mockCharacters = [createTestCharacter(id: 2, name: "Morty")]
        viewModel.searchText = "morty"
        try? await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertEqual(viewModel.characters?.count, 1)
        XCTAssertEqual(viewModel.characters?.first?.name, "Morty")
    }
        
    @MainActor
    func testViewModelSetsLoadingStateDuringSearch() async {
        let mockRepo = MockNetworkManager()
        mockRepo.delay = 0.2
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "rick"
        
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertTrue(viewModel.isLoading)
        
        try? await Task.sleep(nanoseconds: 300_000_000)
        
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNotNil(viewModel.characters)
    }
    
    @MainActor
    func testViewModelClearsErrorOnNewSearch() async {
        let mockRepo = MockNetworkManager()
        mockRepo.shouldFail = true
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "Test"
        try? await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertNotNil(viewModel.errorMessage)
        
        mockRepo.shouldFail = false
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        viewModel.searchText = "rick"
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertNotNil(viewModel.characters)
    }
    
    @MainActor
    func testViewModelClearsPreviousResultsOnNewSearch() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "rick"
        try? await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertEqual(viewModel.characters?.count, 1)
        
        mockRepo.mockCharacters = []
        viewModel.searchText = "nonexistent"
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertEqual(viewModel.characters?.count, 0)
    }
        
    @MainActor
    func testViewModelDebouncesRapidSearchInputs() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "r"
        viewModel.searchText = "ri"
        viewModel.searchText = "ric"
        viewModel.searchText = "rick"
        
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertEqual(mockRepo.callCount, 1, "Debouncing should prevent multiple rapid calls")
        XCTAssertEqual(viewModel.characters?.count, 1)
    }
    
    @MainActor
    func testViewModelDebouncesWithDelay() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "r"
        try? await Task.sleep(nanoseconds: 200_000_000)
        
        viewModel.searchText = "rick"
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        XCTAssertEqual(viewModel.characters?.count, 1)
    }
    
    
    @MainActor
    func testViewModelHandlesURLWithSpecialCharacters() async {
        let mockRepo = MockNetworkManager()
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "rick & morty"
        try? await Task.sleep(nanoseconds: 600_000_000)

        XCTAssertNotNil(viewModel.characters)
    }
    
    @MainActor
    func testViewModelHandlesConcurrentSearches() async {
        let mockRepo = MockNetworkManager()
        mockRepo.delay = 0.1
        mockRepo.mockCharacters = [createTestCharacter(id: 1, name: "Rick")]
        let viewModel = CharacterListViewModel(repository: mockRepo)

        viewModel.searchText = "a"
        viewModel.searchText = "ab"
        viewModel.searchText = "abc"
        
        try? await Task.sleep(nanoseconds: 700_000_000)
        
        XCTAssertNotNil(viewModel.characters)
    }
}
