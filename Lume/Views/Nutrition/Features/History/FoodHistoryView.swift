//
//  FoodHistoryView.swift
//  NutriMeal
//
//  Created by Adil Maxutov on 24.03.2026.
//

import SwiftUI

struct FoodHistoryView: View {
    @StateObject private var viewModel: FoodAnalysisViewModel
    @State private var selectedDate = Date()
    
    let backgroundColor = Color(.systemGroupedBackground)
    let accentColor = Color.green
    
    init(openAIService: OpenAIService, foodHistoryService: FoodHistoryService) {
        _viewModel = StateObject(wrappedValue: FoodAnalysisViewModel(
            openAIService: openAIService,
            foodHistoryService: foodHistoryService
        ))
    }
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Calendar
                VStack {
                    DatePicker(
                        "Select Date",
                        selection: $selectedDate,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)
                    .accentColor(accentColor)
                    .padding(10)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(20)
                    .padding()
                }
                
                let foodItems = viewModel.getFoodItemsForDate(selectedDate)
                
                if foodItems.isEmpty {
                    VStack(spacing: 15) {
                        Image(systemName: "tray.and.arrow.down")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No entries for this day")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(foodItems) { foodItem in
                                NavigationLink(destination: ResultDetailView(
                                    foodItem: foodItem,
                                    accentColor: accentColor,
                                    onReset: nil
                                )) {
                                    FoodHistoryRow(foodItem: foodItem, accentColor: accentColor)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
        }
        .navigationTitle("History")
    }
}

// MARK: - History of food scanning
struct FoodHistoryRow: View {
    let foodItem: FoodItem
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            if let imageData = foodItem.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 70, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Image("noimgfood")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 70, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(foodItem.name)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text("\(Int(foodItem.calories)) kcal")
                        .font(.subheadline)
                        .foregroundColor(accentColor)
                        .bold()
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text(foodItem.date, style: .time)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                // Nutrient mini-data
                HStack(spacing: 10) {
                    MiniNutrientLabel(value: "\(Int(foodItem.protein))g", color: .blue)
                    MiniNutrientLabel(value: "\(Int(foodItem.carbs))g", color: .orange)
                    MiniNutrientLabel(value: "\(Int(foodItem.fat))g", color: .purple)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray.opacity(0.5))
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct MiniNutrientLabel: View {
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 4, height: 4)
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.gray)
        }
    }
}

struct FoodDetailView: View {
    let foodItem: FoodItem
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let imageData = foodItem.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 300)
                        .cornerRadius(10)
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    Text(foodItem.name)
                        .font(.title)
                        .bold()
                    
                    HStack {
                        NutrientCard(title: "Calories", value: "\(Int(foodItem.calories))")
                        NutrientCard(title: "Protein", value: "\(Int(foodItem.protein))g")
                        NutrientCard(title: "Carbs", value: "\(Int(foodItem.carbs))g")
                        NutrientCard(title: "Fat", value: "\(Int(foodItem.fat))g")
                    }
                    
                    Text("Ingredients")
                        .font(.headline)
                        .padding(.top)
                    
                    ForEach(foodItem.ingredients) { ingredient in
                        HStack {
                            Text(ingredient.name)
                            Spacer()
                            Text("\(Int(ingredient.amount.rounded())) \(ingredient.unit)")
                            Text("(\(Int(ingredient.calories.rounded())) cal)")
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 5)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Food Details")
    }
} 
