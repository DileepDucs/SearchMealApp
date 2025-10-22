//
//  ContentView.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 22/10/25.
//

import SwiftUI

struct MealsListView: View {
    @StateObject private var viewModel = SearchViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // Search bar
                TextField("Search meal...", text: $searchText, onCommit: {
                    Task {
                        await viewModel.fetchItem(with: searchText)
                    }
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                
                // Grid of meals
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(viewModel.meals) { meal in
                            NavigationLink(destination: MealDetailView(meal: meal)) {
                                MealCardView(meal: meal)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Meal Search")
        }
        .task {
            await viewModel.fetchItem(with: "chicken")
        }
    }
}

#Preview {
    MealsListView()
}
