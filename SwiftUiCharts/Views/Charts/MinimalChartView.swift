//
//  MinimalChartView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI
import Charts

struct MinimalChartView: View {
    @StateObject private var vm = ChartViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Minimal Chart")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Basic line chart with daily calorie tracking")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Chart(vm.entries) { item in
                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Calories", item.calories)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(.blue)
                
                PointMark(
                    x: .value("Date", item.date),
                    y: .value("Calories", item.calories)
                )
                .foregroundStyle(.blue)
                .symbolSize(30)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 3)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let calories = value.as(Double.self) {
                            Text("\(Int(calories))")
                        }
                    }
                }
            }
            .frame(height: 220)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .padding()
    }
}

#Preview {
    MinimalChartView()
}
