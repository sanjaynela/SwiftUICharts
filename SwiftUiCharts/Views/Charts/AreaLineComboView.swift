//
//  AreaLineComboView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI
import Charts

struct AreaLineComboView: View {
    @StateObject private var vm = ChartViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Area + Line Combo")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Combined area and line chart for better visual context")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Chart(vm.entries) { item in
                // Area mark for visual context
                AreaMark(
                    x: .value("Date", item.date),
                    y: .value("Calories", item.calories)
                )
                .foregroundStyle(.linearGradient(
                    colors: [.blue.opacity(0.3), .blue.opacity(0.1), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                
                // Line mark for precise tracking
                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Calories", item.calories)
                )
                .lineStyle(.init(lineWidth: 3))
                .foregroundStyle(.blue)
                
                // Point marks for data points
                PointMark(
                    x: .value("Date", item.date),
                    y: .value("Calories", item.calories)
                )
                .foregroundStyle(.blue)
                .symbolSize(25)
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
            
            // Description
            Text("The area provides visual weight to show calorie trends, while the line shows precise daily values.")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    AreaLineComboView()
}
