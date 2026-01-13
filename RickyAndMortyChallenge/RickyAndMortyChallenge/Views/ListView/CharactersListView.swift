//
//  CharactersListView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI

struct CharactersListView: View {
    @State private var layoutMode: LayoutMode = .list
    @State private var showErrorAlert = false

    @Bindable var viewModel: CharacterListViewModel

    var body: some View {
        NavigationStack {
            VStack {
                // Loading indicator
                if viewModel.isLoading {
                    LoadingView()
                        .padding(.top)
                }
                // Main content (list or grid)
                CharactersContentView(layoutMode: layoutMode, characters: viewModel.characters)
            }
            .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search characters...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ToggleLayoutButton(layoutMode: $layoutMode)
                }
            }
            .navigationTitle("Characters")
            .onChange(of: viewModel.errorMessage) { oldValue, newValue in
                if newValue != nil {
                    showErrorAlert = true
                }
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred.")
            }
        }
    }
    
    struct LoadingView: View {
        var body: some View {
            ProgressView("Loading...")
        }
    }
    
}

