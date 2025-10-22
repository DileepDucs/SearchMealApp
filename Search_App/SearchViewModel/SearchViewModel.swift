//
//  SearchViewModel.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 22/10/25.
//

import Foundation

@MainActor
class SearchViewModel: ObservableObject {
    @Published var searchItem: SearchItem?
    @Published var meals: [Meal] = []
    
    func fetchItem( with query: String) async {
        do {
            let results: SearchItem = try await APIClient.shared.search(
                baseURL: "https://www.themealdb.com/api/json/v1/1/search.php?s=\(query)",
                queryItems: []
            )
            self.meals = results.meals ?? []
        } catch {
            print("❌", error.localizedDescription)
        }
    }
}
