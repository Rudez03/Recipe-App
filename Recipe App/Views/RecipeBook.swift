//
//  RecipeBook.swift
//  Recipe App
//
//  Created by Chacho on 2/21/26.
//

import SwiftUI
import SwiftData

struct RecipeBook: View {
	@State private var isShowingRecipe = false
	@State private var searchText = ""
	
	// Category
	@Query(sort: \Recipe.name, order: .forward)
	private var recipes: [Recipe]
	@State private var selectedCategory: RecipeCategory? = nil
	
	@Environment(\.modelContext) private var modelContext
	
	// MARK: - Columns def
	let columns = [
		GridItem(.flexible(), spacing: 12),
		GridItem(.flexible(), spacing: 12)
	]
	
	// MARK: - Recipe filter
	var recipesShown: [Recipe]  {
		return recipes.filter { recipe in
			let matchesSearch = searchText.isEmpty || recipe.name.lowercased().contains(searchText.lowercased())
			let matchesCategory: Bool
			if let selectedCategory {
				matchesCategory = recipe.categories.contains(selectedCategory)
			} else  {
				matchesCategory = true
			}
			return matchesCategory && matchesSearch
		}
		.sorted {
			$0.name.localizedStandardCompare($1.name) == .orderedAscending
		}
	}
// body
	var body: some View {
		NavigationStack {
			ScrollView {
				VStack {
					VStack(alignment: .leading, spacing: 4){
						Text("FROM MY KITCHEN")
							.font(.system(.caption, weight: .medium))
                            .foregroundStyle(Color.accentColor)
						
						Text("Recipe Book")
							.font(.system(.largeTitle, design: .serif, weight: .semibold))
						
						Text("A little collection of delicious things.")
							.font(.subheadline)
							.foregroundStyle(.secondary)
					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(.horizontal)
					
					// Search bar
					HStack{
						Image(systemName: "magnifyingglass")
							.foregroundStyle(.secondary)
                        TextField(
                            "Search recipes",
                            text: $searchText,
                            prompt: Text("Search recipes")
                                .foregroundStyle(Color.secondaryText)
                        )
						if !searchText.isEmpty {
							Button {
								searchText = ""
							} label: {
								Image(systemName: "xmark.circle.fill")
									.foregroundStyle(.secondary)
									.font(.subheadline)
							}
							.buttonStyle(.plain)
						}
					}
					.padding(10)
					.background{
						Capsule()
							.fill(Color.cardBackground)
						
					}
                    .padding(.top,8)
					.padding(.horizontal)
					
					// filters
					ScrollView(.horizontal) {
						HStack(spacing: 8){
							Button{
								selectedCategory = nil
							} label: {
								Label("All", systemImage: "book")
									.font(.system(.subheadline, weight: .medium))
									.padding(.horizontal, 12)
									.padding(.vertical, 8)
									.foregroundStyle(selectedCategory != nil ? Color.neutralIcon: Color.categoryNeutral)
									.background{
										Capsule()
											.fill(selectedCategory != nil ? Color.categoryNeutral: Color.neutralIcon)
									}
							}
							.buttonStyle(.plain)
							
							ForEach(RecipeCategory.allCases, id: \.self) { category in
								Button {
									selectedCategory = selectedCategory == category ? nil : category
								} label: {
									Label(category.displayName, systemImage: category.iconName)
										.font(.system(.subheadline, weight: .medium))
										.padding(.horizontal, 12)
										.padding(.vertical, 8)
										.foregroundStyle(selectedCategory == category ? category.tagColor : category.iconColor)
										.background{
											Capsule()
												.fill(selectedCategory == category ? category.iconColor : category.tagColor)
										}
								}
								.buttonStyle(.plain)
								
							}
						}
						.padding(.horizontal)
					}
					.scrollIndicators(.hidden)
                    .padding(.top,4)
                    
// Section header/Recipe count
                    HStack{
                        Text(selectedCategory?.displayName ?? "My Recipes" )
                            .font(.system(.title2, design: .serif, weight: .semibold))
                        Spacer()
                        
                        Text("\(recipesShown.count) \(recipesShown.count == 1 ? "recipe" : "recipes")")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                    
					
					//                    HStack(spacing: 6) {
					//                        Spacer()
					//                        Menu {
					//                            Picker("Category", selection: $selectedCategory) {
					//                                Text("All Recipes")
					//                                    .tag(nil as RecipeCategory?)
					//                                ForEach(RecipeCategory.allCases, id: \.self) { category in
					//                                    Text(category.displayName)
					//                                        .tag(Optional(category))
					//                                }
					//                            }
					//                        } label: {
					//                            HStack(spacing: 6) {
					//                                Image(systemName: "slider.horizontal.3")
					//                                Text(selectedCategory?.displayName ?? "All Recipes")
					//                                Image(systemName: "chevron.down")
					//                                    .font(.caption)
					//                            }
					//                            .padding(.horizontal, 12)
					//                            .padding(.vertical, 8)
					//                            .glassEffect(.regular, in: Capsule())
					//                        }
					//                        .accessibilityLabel("Filter recipes")
					//                    }
					//                    .padding(.horizontal)
                    
                    
					Group {
						// Empty State
						if recipes.isEmpty {
							ContentUnavailableView(
								"No Recipes Yet",
								systemImage: "book.closed",
								description: Text("Your saved recipes will appear here.")
							)
						} else if recipesShown.isEmpty{
							if !searchText.isEmpty {
								ContentUnavailableView.search
							} else if let selectedCategory {
								ContentUnavailableView("No recipes in \(selectedCategory.displayName)", systemImage: "book.closed")
							}
						} else {
							
							LazyVGrid(columns: columns, spacing: 12){
								ForEach(recipesShown) { recipe in
									NavigationLink {
										RecipeDetail(recipe: recipe)
									} label: {
										RecipeCard(recipe: recipe)
										
									}
									.buttonStyle(.plain)
								}
							}
							.frame(maxWidth: .infinity, alignment: .leading)
							.padding(.horizontal)
							
							
						}
					}
                    .padding(.top, 4)
				}
                .foregroundStyle(Color.primaryText, Color.secondaryText)
				//.navigationTitle("Recipe Book")
				//.searchable(text: $searchText, placement: .navigationBarDrawer)
				// MARK: - Toolbar
				.toolbar {
					ToolbarItem(placement: .topBarTrailing) {
						Button(action: {
							isShowingRecipe.toggle()
						}) {
							HStack{
								Image(systemName: "plus")
                                    .foregroundStyle(Color.accentColor)
							}
						}
					}
				}
			}
			.background(Color.appBackground)
			.fullScreenCover(isPresented: $isShowingRecipe) {
			} content: {
				NavigationStack {
					NewRecipe{ savedRecipe in
						modelContext.insert(savedRecipe)
					}
				}
			}
		}
		
		
	}
}

#Preview {
	RecipeBook()
		.modelContainer(SampleData.shared.modelContainer)
}

#Preview("Empty Book") {
	RecipeBook()
		.modelContainer(for: [Recipe.self, Ingredient.self, RecipeStep.self], inMemory: true)
}
