//
//  FoodAnalysisViewModel.swift
//  NutriMeal
//
//  Created by Adil Maxutov on 24.03.2026.
//


import Foundation
import SwiftUI
import Combine

@MainActor
class FoodAnalysisViewModel: ObservableObject {
    @Published var currentFoodItem: FoodItem?
    @Published var isAnalyzing = false
    @Published var error: String?
    
    private let openAIService: OpenAIService
    private let foodHistoryService: FoodHistoryService
    
    init(openAIService: OpenAIService, foodHistoryService: FoodHistoryService) {
        self.openAIService = openAIService
        self.foodHistoryService = foodHistoryService
    }
    
    func analyzeImage(_ imageData: Data) async {
        isAnalyzing = true
        error = nil
        do {
            let foodItem = try await openAIService.analyzeFoodImage(imageData)
            currentFoodItem = foodItem
            foodHistoryService.saveFoodItem(foodItem)
        } catch {
            print(String(describing: error))
            self.error = error.localizedDescription
        }
        isAnalyzing = false
    }
    
    func updateFoodItem(_ foodItem: FoodItem) {
        currentFoodItem = foodItem
        foodHistoryService.saveFoodItem(foodItem)
    }
    
    func deleteFoodItem(_ foodItem: FoodItem) {
        foodHistoryService.deleteFoodItem(foodItem)
        if currentFoodItem?.id == foodItem.id {
            currentFoodItem = nil
        }
    }
    
    func getFoodItemsForDate(_ date: Date) -> [FoodItem] {
        foodHistoryService.getFoodItemsForDate(date)
    }
} 

extension FoodAnalysisViewModel {
    // Number of all meals (real from UserDefaults)
    var totalMealsCount: String {
        "\(foodHistoryService.getAllFoodItems().count)"
    }
    
    // Streak
    var currentStreak: String {
        let history = foodHistoryService.getAllFoodItems()
        guard !history.isEmpty else { return "0" }
        
        let calendar = Calendar.current
        let dates = history.map { calendar.startOfDay(for: $0.date) }
        // Date sorting
        let uniqueDates = Array(Set(dates)).sorted(by: >)
        
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())
        
        if !uniqueDates.contains(checkDate) {
            if let yesterday = calendar.date(byAdding: .day, value: -1, to: checkDate) {
                checkDate = yesterday
            }
        }
        
        for date in uniqueDates {
            if date == checkDate {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else if date < checkDate {
                break
            }
        }
        
        return "\(streak)"
    }
}
