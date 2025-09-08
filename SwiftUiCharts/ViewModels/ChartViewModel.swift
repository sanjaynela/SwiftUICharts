//
//  ChartViewModel.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import Foundation
import SwiftUI

@MainActor
final class ChartViewModel: ObservableObject {
    @Published var entries: [DailyCalories] = []
    @Published var selectedEntry: DailyCalories?
    @Published var calorieGoal = CalorieGoal.defaultGoal
    
    init() {
        generateSampleData()
    }
    
    func generateSampleData() {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -14, to: Date())!
        
        entries = (0..<15).compactMap { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: start)!
            
            // Create realistic calorie patterns
            let baseCalories: Double
            let isCheatDay: Bool
            let hasWorkout: Bool
            
            // Simulate patterns
            switch offset % 7 {
            case 0: // Sunday - cheat day
                baseCalories = Double.random(in: 2800...3200)
                isCheatDay = true
                hasWorkout = false
            case 1: // Monday - workout day
                baseCalories = Double.random(in: 2000...2400)
                isCheatDay = false
                hasWorkout = true
            case 2, 4: // Tuesday, Thursday - normal days
                baseCalories = Double.random(in: 1800...2200)
                isCheatDay = false
                hasWorkout = Bool.random()
            case 3: // Wednesday - workout day
                baseCalories = Double.random(in: 1900...2300)
                isCheatDay = false
                hasWorkout = true
            case 5: // Friday - slightly higher
                baseCalories = Double.random(in: 2000...2500)
                isCheatDay = false
                hasWorkout = Bool.random()
            case 6: // Saturday - weekend
                baseCalories = Double.random(in: 2100...2600)
                isCheatDay = false
                hasWorkout = Bool.random()
            default:
                baseCalories = Double.random(in: 1800...2400)
                isCheatDay = false
                hasWorkout = false
            }
            
            return DailyCalories(
                date: date,
                calories: baseCalories,
                isCheatDay: isCheatDay,
                hasWorkout: hasWorkout
            )
        }
    }
    
    func selectEntry(_ entry: DailyCalories?) {
        selectedEntry = entry
    }
    
    var averageCalories: Double {
        guard !entries.isEmpty else { return 0 }
        return entries.map(\.calories).reduce(0, +) / Double(entries.count)
    }
    
    var totalCalories: Double {
        entries.map(\.calories).reduce(0, +)
    }
    
    var daysOverGoal: Int {
        entries.filter { $0.calories > calorieGoal.dailyTarget }.count
    }
    
    var workoutDays: Int {
        entries.filter(\.hasWorkout).count
    }
    
    var cheatDays: Int {
        entries.filter(\.isCheatDay).count
    }
}
