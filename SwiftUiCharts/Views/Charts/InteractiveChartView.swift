//
//  InteractiveChartView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI
import Charts

struct InteractiveChartView: View {
    @StateObject private var vm = ChartViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Interactive Chart")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Tap and drag to inspect specific data points")
                .font(.caption)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Chart(vm.entries) { item in
                    LineMark(
                        x: .value("Date", item.date),
                        y: .value("Calories", item.calories)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(.blue)
                    
                    AreaMark(
                        x: .value("Date", item.date),
                        y: .value("Calories", item.calories)
                    )
                    .foregroundStyle(.linearGradient(
                        colors: [.blue.opacity(0.4), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    
                    PointMark(
                        x: .value("Date", item.date),
                        y: .value("Calories", item.calories)
                    )
                    .foregroundStyle(.blue)
                    .symbolSize(30)
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        if let plotFrame = proxy.plotFrame {
                                            let location = CGPoint(
                                                x: value.location.x - geo[plotFrame].origin.x,
                                                y: 0
                                            )
                                            
                                            if let date: Date = proxy.value(atX: location.x) {
                                                let selected = vm.entries.min { entry1, entry2 in
                                                    abs(entry1.date.timeIntervalSince(date)) < abs(entry2.date.timeIntervalSince(date))
                                                }
                                                vm.selectEntry(selected)
                                            }
                                        }
                                    }
                                    .onEnded { _ in
                                        vm.selectEntry(nil)
                                    }
                            )
                    }
                }
                .chartOverlay { proxy in
                    if let selected = vm.selectedEntry {
                        let xPos = proxy.position(forX: selected.date) ?? 0
                        
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 2)
                            .position(
                                x: xPos,
                                y: proxy.plotSize.height / 2
                            )
                    }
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
                
                if let selected = vm.selectedEntry {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Selected Day")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(selected.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.headline)
                            
                            Text("\(Int(selected.calories)) calories")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            if selected.isCheatDay {
                                Label("Cheat Day", systemImage: "birthday.cake")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            
                            if selected.hasWorkout {
                                Label("Workout", systemImage: "figure.run")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
    }
}

#Preview {
    InteractiveChartView()
}
