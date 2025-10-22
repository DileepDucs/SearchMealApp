//
//  MealCardView.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 23/10/25.
//

import SwiftUI

struct MealCardView: View {
    let meal: Meal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let urlString = meal.strMealThumb, let url = URL(string: urlString){
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 120)
                        .clipped()
                } placeholder: {
                    Color.gray.opacity(0.2)
                        .frame(height: 120)
                        .overlay(ProgressView())
                }
            } else {
                Color.gray.opacity(0.2)
                    .frame(height: 120)
            }

            Text(meal.strMeal ?? "")
                .font(.headline)
                .lineLimit(1)

            Text(meal.strInstructions ?? "")
                .font(.caption)
                .lineLimit(2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
