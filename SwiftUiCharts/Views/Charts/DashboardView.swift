//
//  DashboardView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI
import Charts

struct DashboardView: View {
    @StateObject private var vm = ChartViewModel()
    
    private var chartContent: some View {
        Chart(vm.entries) { item in
            thresholdBand()
            areaMark(for: item)
            lineMark(for: item)
            pointMark(for: item)
        }
    }
    
    @ChartContentBuilder
    private func thresholdBand() -> some ChartContent {
        // Goal line
        RuleMark(y: .value("Goal", vm.calorieGoal.dailyTarget))
            .foregroundStyle(.green)
            .lineStyle(.init(lineWidth: 1.5, dash: [5, 5]))
        
        // Goal band (subtle background)
        RectangleMark(
            xStart: .value("Date", vm.entries.first?.date ?? Date()),
            xEnd: .value("Date", vm.entries.last?.date ?? Date()),
            yStart: .value("Goal", vm.calorieGoal.dailyTarget - 50),
            yEnd: .value("Goal", vm.calorieGoal.dailyTarget + 50)
        )
        .foregroundStyle(.green.opacity(0.1))
    }
    
    @ChartContentBuilder
    private func areaMark(for item: DailyCalories) -> some ChartContent {
        AreaMark(
            x: .value("Date", item.date),
            y: .value("Calories", item.calories)
        )
        .foregroundStyle(.linearGradient(
            colors: [.blue.opacity(0.3), .blue.opacity(0.1), .clear],
            startPoint: .top,
            endPoint: .bottom
        ))
    }
    
    @ChartContentBuilder
    private func lineMark(for item: DailyCalories) -> some ChartContent {
        LineMark(
            x: .value("Date", item.date),
            y: .value("Calories", item.calories)
        )
        .lineStyle(.init(lineWidth: 3))
        .foregroundStyle(.blue)
    }
    
    @ChartContentBuilder
    private func pointMark(for item: DailyCalories) -> some ChartContent {
        PointMark(
            x: .value("Date", item.date),
            y: .value("Calories", item.calories)
        )
        .foregroundStyle(pointColor(for: item))
        .symbolSize(35)
        .symbol(pointSymbol(for: item))
    }
    
    private func pointColor(for item: DailyCalories) -> Color {
        if item.calories > vm.calorieGoal.dailyTarget {
            return .red
        } else if item.isCheatDay {
            return .orange
        } else if item.hasWorkout {
            return .green
        } else {
            return .blue
        }
    }
    
    private func pointSymbol(for item: DailyCalories) -> some ChartSymbolShape {
        if item.isCheatDay {
            return .diamond
        } else if item.hasWorkout {
            return .square
        } else {
            return .circle
        }
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calorie Tracker Dashboard")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Track your daily calorie intake and progress")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }
    
    private var summaryCardsView: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            SummaryCard(
                title: "Average Daily",
                value: "\(Int(vm.averageCalories))",
                subtitle: "calories",
                color: .blue,
                icon: "chart.line.uptrend.xyaxis"
            )
            
            SummaryCard(
                title: "Days Over Goal",
                value: "\(vm.daysOverGoal)",
                subtitle: "of \(vm.entries.count) days",
                color: .orange,
                icon: "exclamationmark.triangle"
            )
            
            SummaryCard(
                title: "Workout Days",
                value: "\(vm.workoutDays)",
                subtitle: "this period",
                color: .green,
                icon: "figure.run"
            )
            
            SummaryCard(
                title: "Cheat Days",
                value: "\(vm.cheatDays)",
                subtitle: "this period",
                color: .red,
                icon: "birthday.cake"
            )
        }
        .padding(.horizontal)
    }
    
    private var mainChartView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Daily Calorie Intake")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            chartContent
                .chartOverlay { proxy in
                    chartOverlayContent(proxy: proxy)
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
                .frame(height: 320)
                .padding(.horizontal)
                .padding(.top, 20)
                .padding(.bottom, 10)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                .padding(.horizontal)
        }
    }
    
    private func chartOverlayContent(proxy: ChartProxy) -> some View {
        GeometryReader { geo in
            let annotatedEntries = vm.entries.filter { $0.isCheatDay || $0.hasWorkout }
            let positionedAnnotations = calculateAnnotationPositions(entries: annotatedEntries, proxy: proxy, geo: geo)
            
            ForEach(positionedAnnotations, id: \.entry.id) { positionedAnnotation in
                if let plotFrame = proxy.plotFrame {
                    annotationView(
                        for: positionedAnnotation.entry, 
                        at: positionedAnnotation.x, 
                        plotFrame: geo[plotFrame],
                        yOffset: positionedAnnotation.yOffset
                    )
                }
            }
        }
    }
    
    private func calculateAnnotationPositions(entries: [DailyCalories], proxy: ChartProxy, geo: GeometryProxy) -> [PositionedAnnotation] {
        var positions: [PositionedAnnotation] = []
        let minSpacing: CGFloat = 100 // Minimum spacing between annotations
        let verticalStep: CGFloat = 40 // Vertical spacing between overlapping annotations
        let baseOffset: CGFloat = -40 // Start higher to avoid cutoff
        
        // Sort entries by date to process them in order
        let sortedEntries = entries.sorted { $0.date < $1.date }
        
        for entry in sortedEntries {
            if let x = proxy.position(forX: entry.date) {
                // Calculate Y offset to avoid overlaps
                var yOffset: CGFloat = baseOffset
                var level = 0
                
                // Check for overlaps with existing annotations
                for existingPosition in positions {
                    let distance = abs(x - existingPosition.x)
                    if distance < minSpacing {
                        // If too close, move to next level
                        level += 1
                        yOffset = baseOffset - (CGFloat(level) * verticalStep)
                    }
                }
                
                positions.append(PositionedAnnotation(entry: entry, x: x, yOffset: yOffset))
            }
        }
        
        return positions
    }
    
    private func annotationView(for entry: DailyCalories, at x: CGFloat, plotFrame: CGRect, yOffset: CGFloat) -> some View {
        ZStack(alignment: .top) {
            verticalLine(for: entry, at: x, plotFrame: plotFrame)
            annotationLabel(for: entry, at: x, plotFrame: plotFrame, yOffset: yOffset)
        }
    }
    
    private func verticalLine(for entry: DailyCalories, at x: CGFloat, plotFrame: CGRect) -> some View {
        Rectangle()
            .fill(annotationColor(for: entry))
            .frame(width: 2)
            .position(
                x: x,
                y: plotFrame.origin.y + plotFrame.height / 2
            )
    }
    
    private func annotationLabel(for entry: DailyCalories, at x: CGFloat, plotFrame: CGRect, yOffset: CGFloat) -> some View {
        Text(annotationText(for: entry))
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                annotationColor(for: entry).opacity(0.2),
                in: Capsule()
            )
            .foregroundColor(annotationColor(for: entry))
            .offset(
                x: x - plotFrame.midX,
                y: yOffset
            )
    }
    
    private func annotationColor(for entry: DailyCalories) -> Color {
        entry.isCheatDay ? .orange : .green
    }
    
    private func annotationText(for entry: DailyCalories) -> String {
        entry.isCheatDay ? "Cheat Day" : "Workout"
    }
    
    private var goalAnnotationView: some View {
        HStack {
            Rectangle()
                .fill(.green.opacity(0.3))
                .frame(width: 20, height: 4)
                .cornerRadius(2)
            Text("Daily Goal: \(Int(vm.calorieGoal.dailyTarget)) calories")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
    }
    
    private var legendView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Legend")
                .font(.headline)
                .padding(.horizontal)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                LegendItem(color: .blue, text: "Normal Day", symbol: .circle)
                LegendItem(color: .green, text: "Workout Day", symbol: .square)
                LegendItem(color: .orange, text: "Cheat Day", symbol: .diamond)
                LegendItem(color: .red, text: "Over Goal", symbol: .circle)
            }
            .padding(.horizontal)
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            
            summaryCardsView
            
            mainChartView
            
            goalAnnotationView
            
            legendView
        }
        .padding(.vertical)
        .background(Color(.systemGroupedBackground))
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                
                Spacer()
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct LegendItem: View {
    let color: Color
    let text: String
    let symbol: ChartSymbol
    
    var body: some View {
        HStack(spacing: 8) {
            if symbol == .circle {
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
            } else if symbol == .square {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: 12, height: 12)
            } else if symbol == .diamond {
                Diamond()
                    .fill(color)
                    .frame(width: 12, height: 12)
            }
            
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
        }
    }
}

enum ChartSymbol {
    case circle, square, diamond
}

#Preview {
    DashboardView()
}
