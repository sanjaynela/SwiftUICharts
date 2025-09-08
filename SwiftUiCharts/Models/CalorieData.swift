//
//  CalorieData.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import Foundation

struct DailyCalories: Identifiable {
    let id = UUID()
    let date: Date
    let calories: Double
    let isCheatDay: Bool
    let hasWorkout: Bool
    
    init(date: Date, calories: Double, isCheatDay: Bool = false, hasWorkout: Bool = false) {
        self.date = date
        self.calories = calories
        self.isCheatDay = isCheatDay
        self.hasWorkout = hasWorkout
    }
}

struct CalorieGoal {
    let dailyTarget: Double
    let weeklyTarget: Double
    
    static let defaultGoal = CalorieGoal(dailyTarget: 2200, weeklyTarget: 15400)
}

enum ChartType: String, CaseIterable {
    case minimal = "Minimal"
    case interactive = "Interactive"
    case annotated = "Annotated"
    case areaLine = "Area + Line"
    case dashboard = "Dashboard"
    
    var icon: String {
        switch self {
        case .minimal: return "chart.line.uptrend.xyaxis"
        case .interactive: return "hand.tap"
        case .annotated: return "note.text"
        case .areaLine: return "chart.xyaxis.line"
        case .dashboard: return "chart.bar.fill"
        }
    }
}
