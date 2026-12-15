//
//  RecipeDetail.swift
//  Recipe App
//
//  Created by Chacho on 6/3/26.
//

import SwiftUI

struct RecipeDetail: View {
	@State private var isEdit = false
    @Environment(\.dismiss) private var dismiss
	
	@State private var isShowingSteps = false
    
    let recipe: Recipe
    
//MARK: - Scaling
    private var scaleFactor : Double? {
        guard let original = recipe.servings, original > 0 else {
            return nil
        }
		let target = recipe.scaledServings ?? original
		guard target > 0 else { return nil }
		return Double(target) / Double(original)
    }
    
    private func scaling (_ amount: String) -> Double? {
        guard let original = IngredientConversion.parse(amount) else {
            return nil
        }
        guard let factor = scaleFactor else {
            return nil
        }
        
        let result = original * factor
        
        guard result.isFinite else {
            return nil
        }
        return result
    }
    
    private func displayAmount(_ amount: String) -> String {
		if scaleFactor == 1 {
			return amount
		}
		
        guard let scaled = scaling(amount) else {
            return amount
        }
                
        return AmountFormatter.format(original: amount, scaled: scaled)
    }
    
    
// body
    var body: some View {
            ScrollView {
                VStack(alignment: .leading){
                    
// MARK: - Header
                    Text(recipe.name)
                        .font(.largeTitle)
                        .fontWeight(.semibold)
                        .padding(.top, 20)
                        .padding(.bottom, 5)
                    
                    
// MARK: - Time and Servings
                    HStack{
                        Label("\(recipe.displayTime)", systemImage: "clock")
                        Spacer()
                        
                        if let servings = recipe.servings, servings > 0 {
                            Label(
                                    "\(servings) servings",
                                    systemImage: "person.crop.circle"
                                )
                            .padding(5)
                        }
                        else {
							Button {
								isEdit.toggle()
							} label: {
								Label("Add Servings", systemImage: "person.crop.circle")
							}
                           
						}
                    }
                    .padding(.bottom, 3)
					
// Categories
                    if !recipe.categories.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(
                                recipe.categories.sorted { $0.displayName < $1.displayName },
                                id: \.self
                            ) { category in
                                Text(category.displayName)
                                    .font(.subheadline)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical,4)
                                    .glassEffect(
                                        .clear.tint(category.tagColor.opacity(0.8)),
                                        in: Capsule()
                                    )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
// MARK: - Description
                    if !recipe.descrip.isEmpty {
                        Text(recipe.descrip)
                            .font(.body)
                            .multilineTextAlignment(.leading)
                            .padding(.bottom, 20)
                    }
                    
// Servings....
                    if let servings = recipe.servings, servings > 0 {
                    //  Text("original: \(servings) servings")
                        HStack{
                            Button {
								recipe.scaledServings = (recipe.scaledServings ?? servings) - 1
                            } label: {
                                Image(systemName: "minus")
                            }
                            .font(.headline.weight(.semibold))
                            .frame(width: 44, height: 44)
                            .glassEffect(.regular, in: Circle())
                            .accessibilityLabel("Decrease servings")
                            .disabled((recipe.scaledServings ?? servings) <= 1)
                            
                            
                            Text("Making: \(recipe.scaledServings ?? servings) servings")
                                .font(.headline.weight(.semibold))
                                .padding(.horizontal, 8)
                                .frame(height: 44)
                                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
                            
                            Button {
								recipe.scaledServings = (recipe.scaledServings ?? servings) + 1
                            } label: {
                                Image(systemName: "plus")
                            }
                            .font(.headline.weight(.semibold))
                            .frame(width: 44, height: 44)
                            .glassEffect(.regular, in: Circle())
                            .accessibilityLabel("Increase servings")
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 15)
						
						if let selected = recipe.scaledServings, selected != servings {
							Button("Reset") {
								recipe.scaledServings = nil
							}
							.frame(maxWidth: .infinity)
						}
						
                    }
					
                    
// MARK: - Ingredients
                    Text("Ingredients")
                        .font(.title3.bold())

                        .padding(.bottom, 5)
                    
                    
					ForEach(recipe.ingredients) { ingredient in
						if ingredient.isCustom {
							IngredientRow(
								displayText: ingredient.displayText,
								notes: ingredient.notes
							)
						} else {
							IngredientRow(displayText: ingredient.formattedText(lower: displayAmount(ingredient.amount), upperAmount: ingredient.range.map { upper in
								displayAmount(upper)
							}),
										  notes: ingredient.notes)
						}
					}
                    
                    
// MARK: - Instructions
                    Text("Instructions")
                        .font(.title3.bold())
                       // .underline()
                        .padding(.top,5)
                        .padding(.bottom, 5)
                    
                    HStack(alignment: .center){
                        Button("Free-form") {
                            isShowingSteps = false
                        }
                        .disabled(recipe.instructions.isEmpty)
                        .fontWeight(!isShowingSteps ? .bold : .regular)
                        .underline(!isShowingSteps)
                        
                        .padding(.trailing, 20)
                        
                        Button("Step-by-Step") {
                            isShowingSteps = true
                        }
                        .disabled(recipe.steps.isEmpty)
                        .fontWeight(isShowingSteps ? .bold : .regular)
                        .underline(isShowingSteps)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 5)

                    if isShowingSteps {
                        ForEach(
                        recipe.steps.sorted() { firstStep, secondStep in
                            firstStep.step < secondStep.step
                        }
                        ) { recipeStep in
                            RecipeStepDisplay(recipeStep: recipeStep)
                        }
                    }  else {
                        if recipe.instructions.isEmpty {
                            Text("No Instructions Yet...")
                                .frame(maxWidth: .infinity, alignment: .center)
                                .foregroundStyle(.gray)
                        } else {
                            Text(recipe.instructions)
                                .font(.body)
                                .padding(.bottom, 30)
                            Spacer()
                        }
                    }
				
                }
                .padding()
            }
            .onAppear {
                if recipe.instructions.isEmpty && !recipe.steps.isEmpty {
                    isShowingSteps = true
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            //.padding()
        //.navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
		
// MARK: Edit
		.toolbar {
			ToolbarItem {
				Button(action: {
					isEdit.toggle()
				}) {
					HStack{
						Text("Edit")
					}

				}
				.fullScreenCover(isPresented: $isEdit) {
				} content: {
					NavigationStack {
                        EditRecipe(recipe: recipe){
                            dismiss()
                        }
					}
				}
			}
			
		}

    }
}

#Preview {
    NavigationStack {
        RecipeDetail(recipe: Recipe(
            name: "Roasted Garlic Parmesan Chicken Alfredo with Sun-Dried Tomatoes and Fresh Basil",
            descrip: "A rich and creamy homemade Alfredo tossed with grilled chicken, roasted garlic, sun-dried tomatoes, fresh basil, and parmesan cheese. Perfect for testing long text wrapping and overall layout spacing within the recipe detail screen.",
            categories: [.dinner],
            ingredients: [

                Ingredient(
                    name: "Boneless Skinless Chicken Breasts",
                    amount: "2",
                    unit: .pound,
                    notes: "Slice into thin cutlets for quicker cooking and more even browning."
                ),

                Ingredient(
                    name: "Fettuccine Pasta",
                    amount: "16",
                    unit: .ounce
                ),

                Ingredient(
                    name: "Heavy Whipping Cream",
                    amount: "2",
                    unit: .cups,
                    notes: "Bring to room temperature before adding to prevent the sauce from separating."
                ),

                Ingredient(
                    name: "Freshly Grated Parmesan Cheese",
                    amount: "2½",
                    unit: .cups,
                    notes: "Avoid pre-shredded cheese because it contains anti-caking agents that can make the sauce grainy and prevent it from melting smoothly."
                ),

                Ingredient(
                    name: "Roasted Garlic Cloves",
                    amount: "8"
                ),

                Ingredient(
                    name: "Sun-Dried Tomatoes Packed in Olive Oil",
                    amount: "¾",
                    unit: .cups,
                    notes: "Drain well before chopping into bite-sized pieces."
                ),

                Ingredient(
                    name: "Fresh Basil Leaves",
                    amount: "¼",
                    unit: .cups
                ),

                Ingredient(
                    name: "Kosher Salt"
                ),

                Ingredient(
                    name: "Freshly Cracked Black Pepper"
                ),

                Ingredient(
                    name: "Unsalted Butter",
                    amount: "4",
                    unit: .tablespoon
                ),

                Ingredient(
                    name: "Italian Seasoning Blend",
                    amount: "2",
                    unit: .teaspoon,
                    notes: "If using homemade seasoning, increase the oregano slightly for additional flavor."
                ),

                Ingredient(
                    name: "Crushed Red Pepper Flakes",
                    amount: "1",
                    unit: .teaspoon
                ),

                Ingredient(
                    name: "Fresh Lemon Juice",
                    amount: "1",
                    unit: .tablespoon
                ),

                Ingredient(
                    name: "Fresh Parsley",
                    amount: "2",
                    unit: .tablespoon
                ),

                Ingredient(
                    name: "Extra Virgin Olive Oil",
                    amount: "2",
                    unit: .tablespoon,
                    notes: "Use a good-quality olive oil because the flavor is noticeable in the finished dish."
                )
            ],
            
            totalMins: 105,
            
            servings: 5,
            
            instructions: """
            1. Bring a large pot of generously salted water to a boil.

            2. Season the chicken with salt, pepper, and Italian seasoning before searing until golden brown.

            3. Remove the chicken and allow it to rest while preparing the sauce.

            4. Melt the butter, cook the roasted garlic until fragrant, then slowly whisk in the heavy cream.

            5. Add the parmesan a little at a time while continuously stirring until completely melted.

            6. Stir in the sun-dried tomatoes, basil, parsley, and lemon juice.

            7. Add the cooked pasta directly into the sauce and toss until every noodle is coated.

            8. Slice the rested chicken and place it over the pasta before serving with additional parmesan and freshly cracked black pepper.
            """,
            
            steps: [ RecipeStep( step: 0, name:"Mix", details: "mix thoroughly")
                    ]
        )
                     
        )
    }
    
}
