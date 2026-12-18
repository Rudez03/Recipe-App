//
//  RecipeCategory.swift
//  Recipe App
//
//  Created by Rudy Serrato III on 9/28/26.
//

import Foundation
import SwiftUI

enum RecipeCategory: String, CaseIterable, Codable, Hashable {
	case breakfast
	case lunch
	case dinner
	case appetizers
	case snacks
	case desserts
	case drinks
    
    var displayName: String {
        switch self {
            case .breakfast: return "Breakfast"
            case .lunch: return "Lunch"
            case .dinner: return "Dinner"
            case .appetizers: return "Appetizers"
            case .snacks: return "Snacks"
            case .desserts: return "Desserts"
            case .drinks: return "Drinks"
        }
    }
    
    var tagColor: Color {
        switch self {
            case .breakfast: return Color.categoryBreakfast
            case .lunch: return Color.categoryLunch
            case .dinner: return Color.categoryDinner
            case .appetizers: return Color.categoryAppetizers
            case .snacks: return Color.categorySnacks
            case .desserts: return Color.categoryDesserts
            case .drinks: return Color.categoryDrinks
        }
    }
    
    var iconName: String {
        switch self {
            case .breakfast: return "sunrise.fill"
            case .lunch: return "pizza.slice"
            case .dinner: return "fork.knife"
            case .appetizers: return "carrot.fill"
            case .snacks: return "popcorn.fill"
            case .desserts: return "birthday.cake.fill"
            case .drinks: return "cup.and.saucer.fill"
        }
    }
    
    var iconColor: Color {
        switch self {
            case .breakfast: return .breakfastIcon
            case .lunch: return .lunchIcon
            case .dinner: return .dinnerIcon
            case .appetizers: return .appetizersIcon
            case .snacks: return .snacksIcon
            case .desserts: return .dessertsIcon
            case .drinks: return .drinksIcon
        }
    }
}
