    //
//  MealDetailView.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 24/10/25.
//

import SwiftUI

struct MealDetailView: View {
    let meal: Meal
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if let urlString = meal.strMealThumb {
                    AsyncImage(url: URL(string: urlString)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.gray
                    }.frame(height: 300)
                        .clipped()
                        .cornerRadius(10)
                } else {
                    Color.gray.opacity(0.2)
                        .frame(height: 120)
                }
                
                Text(meal.strMeal ?? "")
                    .font(.largeTitle)
                    .bold()
                Text(meal.strInstructions ?? "")
                    .font(.body)
            }.padding()
        }.navigationTitle("Meal Details")
            .navigationBarTitleDisplayMode(.automatic)
    }
}
