//
//  RecipeCard.swift
//  Recipe App
//
//  Created by Rudy Serrato III on 3/25/26.
//

import SwiftUI

struct RecipeCard: View {
    var recipe: Recipe
    
    
    var body: some View {
        VStack (alignment: .leading, spacing: 6){
            ZStack{
                RoundedRectangle(cornerRadius: 14)
                    .foregroundStyle(recipe.categories.first?.tagColor ?? Color.categoryNeutral)
                Image(systemName: recipe.categories.first?.iconName ?? "book.closed.fill")
                    .font(.title)
                    .foregroundStyle(recipe.categories.first?.iconColor ?? Color.neutralIcon)
            }
            .frame(height: 90)
            
            Text(recipe.name)
                .font(.system(.title3, design: .serif))
                .fontWeight(.semibold)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .layoutPriority(1)
            
            
            if !recipe.descrip.isEmpty{
                Text(recipe.descrip)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1)
            }
            
            
            Spacer()
            Divider()
            
            
            HStack {
                
                Image(systemName: "clock")
                Text(recipe.displayTime)
                    .lineLimit(1)
                
                Spacer()
                
                if let servings = recipe.servings, servings > 0 {
                    Label("\(servings)", systemImage: "person")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .foregroundStyle(Color.cardBackground)
                
        }
        .overlay{
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.cardBorder, lineWidth: 1)
        }
    }
}

#Preview {
    let recipe = Recipe(name: "Chocolate Chip Cookies",
                        descrip: "Soft and chewy",
                        ingredients: [],
                        totalMins: 20
    )
    
    RecipeCard(recipe: recipe)
}
