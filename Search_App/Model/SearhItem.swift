//
//  SearhItem.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 22/10/25.
//

import Foundation


struct SearchItem: Decodable {
    let meals: [Meal]?
}

struct Meal: Decodable, Identifiable {    
    let idMeal: String?
    let strMeal: String?
    let strCategory: String?
    let strArea: String?
    let strInstructions: String?
    let strMealThumb: String?
    let strTags: String?
    let strYoutube: String?
    
    var id: String { idMeal ?? UUID().uuidString }
}
