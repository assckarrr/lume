//
//  FoodAnalysisView.swift
//  NutriMeal
//
//  Created by Adil Maxutov on 24.03.2026.
//

import SwiftUI

struct FoodAnalysisView: View {
    @StateObject private var viewModel: FoodAnalysisViewModel
    @State private var showingCamera = false
    @State private var showingManualInput = false
    @State private var image: UIImage = UIImage()
    
    @AppStorage("waterAmount") private var waterAmount: Double = 0.0
    @AppStorage("waterGoal") private var waterGoal: Double = 2100.0
    @AppStorage("lastUpdate") private var lastUpdate: String = ""
    @State private var showingGoalAlert = false
    @State private var newGoalString = ""
    
    
    let backgroundColor = Color(.systemGroupedBackground)
    let accentColor = Color.green
    
    init(openAIService: OpenAIService, foodHistoryService: FoodHistoryService) {
        _viewModel = StateObject(wrappedValue: FoodAnalysisViewModel(
            openAIService: openAIService,
            foodHistoryService: foodHistoryService
        ))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                if viewModel.isAnalyzing {
                    VStack(spacing: 20) {
                        ProgressView()
                            .tint(accentColor)
                            .scaleEffect(1.5)
                        Text("Analysing your meal...")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                } else if let foodItem = viewModel.currentFoodItem {
                    ResultDetailView(foodItem: foodItem, accentColor: accentColor) {
                        viewModel.currentFoodItem = nil
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    // Внутри FoodAnalysisView -> else блока:
                } else {
                    EmptyStateView(showingCamera: $showingCamera, showingManualInput: $showingManualInput, viewModel: viewModel, accentColor: accentColor, waterAmount: $waterAmount, waterGoal: $waterGoal, showingGoalAlert: $showingGoalAlert, newGoalString: $newGoalString, lastUpdate: $lastUpdate)
                        .transition(.opacity)
                }
            }
            .navigationTitle("Nutrition Tracking")
        }
        .sheet(isPresented: $showingCamera) {
            ImagePicker(sourceType: UIImagePickerController.SourceType.camera, selectedImage: self.$image, selectedImageURL: Binding.constant(""), imageURL: Binding.constant(""))
        }
        .sheet(isPresented: $showingManualInput) {
            ManualFoodEntryView { newItem in
                viewModel.updateFoodItem(newItem)
            }
        }
        .onChange(of: image) { newValue in
            if let imageData = newValue.jpegData(compressionQuality: 0.8) {
                Task { await viewModel.analyzeImage(imageData) }
            }
        }
    }
}

// MARK: - Детальный вид результата
struct ResultDetailView: View {
    let foodItem: FoodItem
    let accentColor: Color
    var onReset: (() -> Void)? // Optional
    
    let cardBackground = Color(.secondarySystemBackground)
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Image Section
                if let imageData = foodItem.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                        .overlay(
                            RoundedRectangle(cornerRadius: 32)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .padding(.horizontal)
                }
                
                // MARK: - Content Card
                VStack(alignment: .leading, spacing: 24) {
                    // Header: Name and Calories
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(foodItem.name)
                                .font(.system(.title, design: .rounded))
                                .bold()
                                .foregroundColor(.white)
                            
                            Text(foodItem.date.formatted(date: .long, time: .shortened))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 0) {
                            Text("\(Int(foodItem.calories))")
                                .font(.system(.title2, design: .monospaced))
                                .bold()
                                .foregroundColor(accentColor)
                            Text("kcal")
                                .font(.caption2)
                                .bold()
                                .foregroundColor(.gray)
                        }
                    }
                    
                    // Nutrients Badges
                    HStack(spacing: 12) {
                        NutrientBadge(label: "Prot", value: "\(Int(foodItem.protein))g", color: .blue)
                        NutrientBadge(label: "Carbs", value: "\(Int(foodItem.carbs))g", color: .orange)
                        NutrientBadge(label: "Fat", value: "\(Int(foodItem.fat))g", color: .purple)
                    }
                    
                    Divider().background(Color.white.opacity(0.1))
                    
                    // Composition Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Composition")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            ForEach(foodItem.ingredients) { ingredient in
                                HStack {
                                    Circle()
                                        .fill(accentColor.opacity(0.4))
                                        .frame(width: 6, height: 6)
                                    
                                    Text(ingredient.name)
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                    
                                    Spacer()
                                    
                                    Text("\(Int(ingredient.amount)) \(ingredient.unit)")
                                        .font(.footnote.monospacedDigit())
                                        .foregroundColor(.gray)
                                }
                                if ingredient.id != foodItem.ingredients.last?.id {
                                    Divider().background(Color.white.opacity(0.05))
                                }
                            }
                        }
                    }
                    
                    // Action Button
                    if let resetAction = onReset {
                        Button(action: resetAction) {
                            HStack {
                                Image(systemName: "camera.viewfinder")
                                Text("Scan Another Meal")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(accentColor.gradient)
                            .cornerRadius(18)
                            .shadow(color: accentColor.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.top, 10)
                    }
                }
                .padding(24)
                .background(cardBackground)
                .cornerRadius(32)
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
}

// MARK: - Components
struct NutrientBadge: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
            Text(value)
                .font(.subheadline)
                .bold()
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.2), lineWidth: 0.5))
    }
}

struct EmptyStateView: View {
    @Binding var showingCamera: Bool
    @Binding var showingManualInput: Bool
    @ObservedObject var viewModel: FoodAnalysisViewModel
    let accentColor: Color
    
    @Binding var waterAmount: Double
    @Binding var waterGoal: Double
    @Binding var showingGoalAlert: Bool
    @Binding var newGoalString: String
    @Binding var lastUpdate: String
    
    var todayItems: [FoodItem] {
        viewModel.getFoodItemsForDate(Date())
    }
    
    var totalCalories: Double { todayItems.reduce(0) { $0 + $1.calories } }
    var totalProtein: Double { todayItems.reduce(0) { $0 + $1.protein } }
    var totalCarbs: Double { todayItems.reduce(0) { $0 + $1.carbs } }
    var totalFat: Double { todayItems.reduce(0) { $0 + $1.fat } }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 25) {
                // MARK: - Daily Overview Card
                VStack(spacing: 20) {
                    HStack {
                        Text("Today's Overview")
                            .font(.title3.bold())
                        Spacer()
                        Text(Date().formatted(.dateTime.day().month()))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 30) {
                        CalorieRingView(current: totalCalories, color: accentColor)
                        
                        VStack(spacing: 12) {
                            NutrientProgressBar(label: "PROTEIN", value: totalProtein, goal: 150, color: .blue)
                            NutrientProgressBar(label: "CARBS", value: totalCarbs, goal: 250, color: .orange)
                            NutrientProgressBar(label: "FATS", value: totalFat, goal: 70, color: .purple)
                        }
                    }
                }
                .padding(24)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(30)
                
                // MARK: - Water Intake Tracker
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Image(systemName: "drop.fill")
                                    .foregroundColor(.blue)
                                    .font(.caption)
                                Text("Water")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                            }
                            
                            Text("\(Int(waterAmount)) ml")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        // BUtton for changing the goal
                        Button(action: {
                            newGoalString = String(Int(waterGoal))
                            showingGoalAlert = true
                        }) {
                            Text("Goal: \(Int(waterGoal)) ml >")
                                .font(.caption.bold())
                                .foregroundColor(.blue)
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }

                    // Custom Slider
                    VStack(spacing: 12) {
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(height: 12)

                                Capsule()
                                    .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geometry.size.width * CGFloat(min(waterAmount / waterGoal, 1.0)), height: 12)
                            }
                            .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.8), value: waterAmount)
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        let percentage = min(max(0, value.location.x / geometry.size.width), 1)
                                        waterAmount = (percentage * waterGoal)
                                    }
                            )
                        }
                        .frame(height: 12)
                        
                        HStack {
                            Text("0%")
                            Spacer()
                            Text("\(Int((waterAmount / waterGoal) * 100))%")
                                .bold()
                                .foregroundColor(.blue)
                            Spacer()
                            Text("100%")
                        }
                        .font(.caption2)
                        .foregroundColor(.gray)
                    }
                    
                    // Fast buttons
                    HStack(spacing: 12) {
                        QuickWaterButton(label: "+250ml", amount: 250, current: $waterAmount)
                        QuickWaterButton(label: "+500ml", amount: 500, current: $waterAmount)
                        Button(action: { waterAmount = 0 }) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.caption.bold())
                                .padding(10)
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(24)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(30)
                .alert("Daily Goal", isPresented: $showingGoalAlert) {
                    TextField("Enter goal in ml", text: $newGoalString)
                        .keyboardType(.numberPad)
                    Button("Cancel", role: .cancel) { }
                    Button("Save") {
                        if let val = Double(newGoalString) {
                            waterGoal = val
                        }
                    }
                }
                .onAppear {
                    checkAndResetWaterDaily()
                }

                
                // MARK: - Quick Action Card
                VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Text("Analyze Meal").font(.title3.bold())
                                Spacer()
                                Image(systemName: "sparkles").foregroundStyle(accentColor.gradient)
                            }
                            
                            HStack(spacing: 20) {
                                ZStack {
                                    Circle().fill(accentColor.opacity(0.1)).frame(width: 80, height: 80)
                                    Image(systemName: "camera.viewfinder").font(.system(size: 32)).foregroundStyle(accentColor.gradient)
                                }
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Ready to track?").font(.headline)
                                    Text("AI will automatically detect calories.").font(.caption).foregroundColor(.gray)
                                }
                            }
                            
                            Button(action: { showingCamera = true }) {
                                Text("Start Scanning")
                                    .font(.headline).foregroundColor(.black)
                                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(accentColor.gradient).cornerRadius(18)
                            }
                    
                            Button(action: { showingManualInput = true }) {
                                HStack {
                                    Image(systemName: "keyboard")
                                    Text("Add Manually")
                                }
                                .font(.subheadline.bold())
                                .foregroundColor(accentColor)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(accentColor.opacity(0.1))
                                .cornerRadius(18)
                                .overlay(
                                        RoundedRectangle(cornerRadius: 18)
                                            .stroke(accentColor.opacity(0.2), lineWidth: 1)
                                    )
                            }
                        }
                        .padding(24)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(30)
                
                // List of last scanned items
                if !todayItems.isEmpty {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Recent Meals")
                            .font(.system(.headline, design: .rounded))
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(todayItems.reversed().prefix(5)) { item in
                                    NavigationLink(destination: ResultDetailView(foodItem: item, accentColor: accentColor, onReset: nil)) {
                                        Group {
                                            if let data = item.imageData, let img = UIImage(data: data) {
                                                Image(uiImage: img)
                                                    .resizable()
                                            } else {
                                                Image("noimgfood")
                                                    .resizable()
                                            }
                                        }
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 80, height: 80)
                                        .clipShape(RoundedRectangle(cornerRadius: 18))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18)
                                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    
    func checkAndResetWaterDaily() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        
        if lastUpdate != today {
            waterAmount = 0.0
            lastUpdate = today
        }
    }
}



struct NutrientCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

// Ringed progress bar
struct CalorieRingView: View {
    let current: Double
    @AppStorage("dailyCalorieGoal") var goal: Double = 2000.0
    let color: Color
    
    @State private var showingGoalAlert = false
    @State private var newGoalText = ""
    
    var progress: Double {
        min(current / goal, 1.0)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.1), lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color.gradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack {
                let remaining = max(goal - current, 0)
                Text("\(Int(remaining))")
                    .font(.system(.title2, design: .rounded))
                    .bold()
                Text("kcal left")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .frame(width: 120, height: 120)
        .onTapGesture {
            newGoalText = String(Int(goal))
            showingGoalAlert = true
        }
        .alert("Change Calorie Goal", isPresented: $showingGoalAlert) {
            TextField("e.g., 2000", text: $newGoalText)
                .keyboardType(.numberPad)
            
            Button("Save") {
                if let newGoal = Double(newGoalText), newGoal > 0 {
                    goal = newGoal
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Enter your new daily goal")
        }
    }
}

// Horizontal graphic
struct NutrientProgressBar: View {
    let label: String
    let value: Double
    let goal: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.caption2).bold()
                    .foregroundColor(.gray)
                Spacer()
                Text("\(Int(value))g / \(Int(goal))g")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.white.opacity(0.8))
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.05))
                    Capsule()
                        .fill(color.gradient)
                        .frame(width: geo.size.width * min(value / goal, 1.0))
                }
            }
            .frame(height: 6)
        }
    }
}

struct QuickWaterButton: View {
    let label: String
    let amount: Double
    @Binding var current: Double
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                current += amount
            }
        }) {
            Text(label)
                .font(.caption.bold())
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(12)
        }
    }
}

struct ManualFoodEntryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    
    var onSave: (FoodItem) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Meal Details") {
                    TextField("Food Name", text: $name)
                    TextField("Calories (kcal)", text: $calories)
                        .keyboardType(.decimalPad)
                }
                
                Section("Macros (Optional)") {
                    TextField("Protein (g)", text: $protein)
                        .keyboardType(.decimalPad)
                    TextField("Carbs (g)", text: $carbs)
                        .keyboardType(.decimalPad)
                    TextField("Fat (g)", text: $fat)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Manual Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let newItem = FoodItem(
                            name: name.isEmpty ? "Manual Entry" : name,
                            calories: Double(calories) ?? 0,
                            protein: Double(protein) ?? 0,
                            carbs: Double(carbs) ?? 0,
                            fat: Double(fat) ?? 0,
                            date: Date()
                        )
                        onSave(newItem)
                        dismiss()
                    }
                    .disabled(calories.isEmpty)
                }
            }
        }
    }
}




