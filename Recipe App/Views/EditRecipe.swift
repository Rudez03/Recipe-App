//
//  EditRecipe.swift
//  Recipe App
//  
//  Created by Rudy Serrato III on 8/19/26.
//

import SwiftUI
import SwiftData

struct EditRecipe: View {
	@State private var showAlert: Bool = false
	@Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var draft: DraftRecipe
	
// Ingredient edit sheet
	@State private var isShowingIngredient = false
	@State private var selectedIngredient: DraftIngredient?
    
// MARK: - Keyboard
    @FocusState private var isFocused: Bool
	@FocusState private var instructionIsFocused: Bool
    @FocusState private var focusedStep: FocusedStepField?
    
// MARK: - Draft Init
    init(recipe: Recipe, onDelete: @escaping () -> Void) {
        self.recipe = recipe
        _draft = .init(initialValue: DraftRecipe(from: recipe))
        self.onDelete = onDelete
    }
    
//Step by Step view
	@State private var isShowingSteps: Bool = false
    @State private var draggedStepID: UUID?
	
	
    let recipe: Recipe
    var onDelete: () -> Void
	
    var body: some View {
		ScrollViewReader{ proxy in
			ScrollView{
				VStack(alignment: .leading){
// MARK: - Name
					TextField("Recipe Name", text: $draft.name, axis: .vertical)
						.font(.largeTitle)
						.fontWeight(.semibold)
						.padding(.top, 20)
						.padding(.leading)
						.padding(.trailing)
						.padding(.bottom, 5)
						.focused($isFocused)
						.submitLabel(.done)
						.onChange(of: draft.name) { _, newValue in
							guard newValue.contains("\n") else {return}
							
							draft.name = newValue.replacingOccurrences(of: "\n", with: "")
							isFocused = false
						}
					
					HStack{
						
// MARK: hrs
						Image(systemName: "clock")
							.padding(.trailing, -5)
							.padding(.leading)
						
						Picker("Hours", selection: $draft.hours) {
							ForEach(0...24, id: \.self) { hr in
								Text("\(hr) hrs")
									.tag(hr)
							}
						}
						.pickerStyle(.menu)
						.fixedSize(horizontal: true, vertical: false)
						
// MARK: Mins
						Picker("Mins", selection: $draft.mins) {
							ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { min in
								Text("\(min) mins")
									.tag(min)
							}
						}
						.pickerStyle(.menu)
						.fixedSize(horizontal: true, vertical: false)
						
						
						Spacer()
						
// MARK: - Servings
						Image(systemName: "person.crop.circle")
							.padding(.trailing, -5)
						Picker("serving size", selection: $draft.servings) {
							Text("Not Set")
								.tag(nil as Int?)
							
							ForEach( 1...20, id: \.self) { number in
								Text("\(number) servings")
									.tag(Optional(number))
								
							}
						}
						.padding(.trailing)
						
					}
					.pickerStyle(.menu)
					.padding(.bottom)
                    
// MARK: - Categories
                    FlowLayout(spacing: 8) {
                        ForEach(
                            draft.categories.sorted { $0.displayName < $1.displayName },
                            id: \.self
                        ) { category in
                            Text(category.displayName)
                                .fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, 12)
                                .padding(.vertical,6)
                                .glassEffect(
                                    .clear.tint(category.tagColor.opacity(0.8)),
                                    in: Capsule()
                                )
                        }
                    }
                    .padding(.horizontal)
                    
                    Menu {
                        ForEach(RecipeCategory.allCases, id: \.self) { category in
                            Toggle(category.displayName, isOn: Binding(
                                get: {
                                    draft.categories.contains(category)
                                },
                                set: { isSelected in
                                    if isSelected {
                                        draft.categories.insert(category)
                                    } else {
                                        draft.categories.remove(category)
                                    }
                                }
                            ))
                            
                        }
                    } label: {
                        Text("Categories")
                    }
                    .menuActionDismissBehavior(.disabled)
                    .padding(.horizontal)
					
// MARK: - Description
					TextField("Add Description", text: $draft.descrip, axis: .vertical)
						.font(.body)
						.multilineTextAlignment(.leading)
						.padding(.leading)
						.padding(.trailing)
						.padding(.bottom, 30)
						.focused($isFocused)
						.submitLabel(.done)
						.onChange(of: draft.descrip) { oldValue, newValue in
							guard isFocused else { return }
							guard newValue.last == "\n" else { return }
							
							draft.descrip.removeLast()
							isFocused = false
						}
					
					Spacer()
// MARK: - Ingredients
					Text("Ingredients")
						.font(.title3.bold())
						.padding(.leading)
						.padding(.bottom, 5)
					
					
					ForEach(draft.ingredients) { ingredient in
						Button {
							selectedIngredient = ingredient
						} label: {
							IngredientRow(
								displayText: ingredient.displayText,
								notes: ingredient.notes
							)
						}
						.buttonStyle(.plain)
					}
					.padding(.leading)
					.padding(.trailing)
					.sheet(item: $selectedIngredient) { selected in
						NavigationStack{
							IngredientEditor(draftIngredient: selected,
											 onSave: {updatedDraft in
								if let index = draft.ingredients.firstIndex(where: { ingredient in
									ingredient.id == updatedDraft.id
								}) {
									draft.ingredients[index] = updatedDraft
								}
							},
											 onDelete: { draft.ingredients.removeAll( where: { ingredient in
								ingredient.id == selected.id
								
							})
								
							}
											 
							)
							.presentationDetents([.medium])
						}
					}
					
// Add Ingredient Button
					Button(action: {
						isShowingIngredient.toggle()
					}) {
						HStack{
							Image(systemName: "plus.circle")
								.font(.caption)
								.offset(y: 0.2)
							Text("Add Ingredient")
						}
						.foregroundStyle(.gray)
					}
					.padding(.leading)
					.sheet(isPresented: $isShowingIngredient) {
					} content: {
						NavigationStack{
							IngredientEditor{ savedDraft in
								draft.ingredients.append(savedDraft)
							}
							.presentationDetents([.medium])
						}
					}
					
// MARK: - Instructions
					Text("Instructions")
						.font(.title3.bold())
						.padding(.top,5)
						.padding(.leading)
						.padding(.bottom, 5)
					
					HStack(alignment: .center){
						Button("Free-form") {
							isShowingSteps = false
						}
						.fontWeight(!isShowingSteps ? .bold : .regular)
						.underline(!isShowingSteps)
						
						.padding(.trailing, 20)
						
						Button("Step-by-Step") {
							isShowingSteps = true
						}
						.fontWeight(isShowingSteps ? .bold : .regular)
						.underline(isShowingSteps)
					}
					.frame(maxWidth: .infinity, alignment: .center)
					.padding(.bottom, 5)
					
// Free-form
					if !isShowingSteps {
						ZStack(alignment: .topLeading){
							
							TextEditor(text: $draft.instructions)
								.font(.body)
								.focused($instructionIsFocused)
								.multilineTextAlignment(.leading)
                                .frame(minHeight: 200)
							
							
							if draft.instructions.isEmpty {
								Text("Add Instructions")
									.font(.body)
									.padding(.top, 8)
									.padding(.leading, 5)
									.foregroundStyle(.gray)
									.allowsHitTesting(false)
								
							}
						}
						.padding(.leading,  12)
						.padding(.trailing)
						.padding(.top,-10)
						
						Spacer()
						
//  Recipe Step
					} else if isShowingSteps {
						ForEach($draft.steps) { $draftStep in
							RecipeStepRow(
								draftStep: $draftStep,
								draggedStepID: $draggedStepID,
								focusedStep: $focusedStep,
								onDelete: {
									draft.steps.removeAll { step in
										step.id == draftStep.id
									}
									for (index, _) in draft.steps.enumerated() {
										draft.steps[index].step = index
									}
								},
								onRequestScroll: {
									withAnimation {
										proxy.scrollTo(draftStep.id, anchor: .center)
									}
								}
							)
							.onDrop(
								of: [.recipeStep],
								delegate: StepDropDelegate(
									steps: $draft.steps,
									draggedStepID: $draggedStepID,
									targetStepID: draftStep.id
								)
							)
						}
						.padding(.leading)
						.padding( .trailing)
						
						Button("Add Step") {
                            let newStep = DraftRecipeStep(
                                name: "",
                                details: "",
                                step: draft.steps.count
                            )
                            
							draft.steps.append(newStep)
                            DispatchQueue.main.async {
                                withAnimation {
                                    proxy.scrollTo(newStep.id, anchor: .center)
                                }

                                focusedStep = .stepName(newStep.id)
                            }
						}
						.font(.body)
						.padding(.top, 1)
						.padding(.leading)
					}
					
// MARK: - Delete action
					Button(role: .destructive, action: {
						showAlert.toggle()
						
					}) {
						Text("Delete Recipe")
							.font(.body)
							.padding(10)
							.overlay {
								Capsule()
									.stroke(.red)
							}
						
					}
					.frame(maxWidth: .infinity, alignment: .center)
					.confirmationDialog("Are you sure?", isPresented: $showAlert, titleVisibility: .visible) {
						Button("yes, delete", role: .destructive){
							modelContext.delete(recipe)
							onDelete()
						}
						
						Button("Cancel", role: .cancel){
							
						}
					}
					
				}
				
				//.padding(.leading)
				.frame(maxWidth: .infinity, alignment: .leading)
			}
			.frame(maxWidth: .infinity, alignment: .leading)
			// .padding()
			.navigationTitle("Editing Original Recipe")
			.navigationBarTitleDisplayMode(.inline)
//MARK: - Save/Cancel actions
			.toolbar {
				ToolbarItem(placement: .confirmationAction) {
					Button("Save"){
						updateRecipe()
						dismiss()
					}
				}
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel"){
						dismiss()
					}
				}
				
			}
		}
    }
	
}

private extension EditRecipe {
    func updateRecipe() {
        recipe.name = draft.name
        recipe.totalMins = (draft.hours * 60) + draft.mins
        recipe.descrip = draft.descrip
        recipe.categories = draft.categories.sorted { $0.displayName < $1.displayName}
        recipe.servings = draft.servings
        recipe.instructions = draft.instructions
        
       let existingIngredients = recipe.ingredients
		
        for existing in existingIngredients {
            let stillExisting = draft.ingredients.contains(where: { draftIngredient in
                existing.id == draftIngredient.id
            })
            
            if !stillExisting{
                modelContext.delete(existing)
            }
        }
        
        for draftIngredient in draft.ingredients {
            if let matching = existingIngredients.first(where: { existing in
                existing.id == draftIngredient.id
            }) {
                matching.name = draftIngredient.name
                matching.amount = draftIngredient.amount
				matching.isCustom = draftIngredient.isCustom
                matching.range = draftIngredient.range
                matching.unit = draftIngredient.unit
                matching.notes = draftIngredient.notes
            }
            else {
                let newIngredient = Ingredient(
                        name: draftIngredient.name,
                        amount: draftIngredient.amount,
						isCustom: draftIngredient.isCustom,
                        range: draftIngredient.range,
                        unit: draftIngredient.unit,
                        notes: draftIngredient.notes
                    )
                recipe.ingredients.append(newIngredient)
            }
        }
        
		let existingSteps = recipe.steps
		
		for existing in existingSteps {
			let stillExisting = draft.steps.contains(where: { draftStep in
				existing.id == draftStep.id
			})
			
			if !stillExisting{
				modelContext.delete(existing)
			}
		}
		
		for draftStep in draft.steps {
			if let matching = existingSteps.first(where: { existing in
				existing.id == draftStep.id
			}) {
				matching.name = draftStep.name
				matching.details = draftStep.details
				matching.step = draftStep.step
			}
			else {
				let newStep = RecipeStep(
                    step: draftStep.step,
					name: draftStep.name,
					details: draftStep.details
				)
				recipe.steps.append(newStep)
			}
		}
        
        
    }
}


#Preview {
	NavigationStack{
        EditRecipe(recipe: SampleData.shared.sampleRecipe){
            
        }
            .modelContainer(SampleData.shared.modelContainer)
	}
}

#Preview("Empty Edit") {
	EditRecipe(recipe: Recipe(name: ""), onDelete: {})
		.modelContainer(for: [Recipe.self, Ingredient.self, RecipeStep.self], inMemory: true)
}
