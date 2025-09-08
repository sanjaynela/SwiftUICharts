//
//  AnnotationChartView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI
import Charts

struct AnnotationChartView: View {
    @StateObject private var vm = ChartViewModel()
    
    private func pointColor(for item: DailyCalories) -> Color {
        if item.isCheatDay {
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
        .onAppear {
            // Force chart to update when overlay appears
            print("Chart overlay appeared with \(vm.entries.filter { $0.isCheatDay || $0.hasWorkout }.count) annotations")
        }
    }
    
    private func calculateAnnotationPositions(entries: [DailyCalories], proxy: ChartProxy, geo: GeometryProxy) -> [PositionedAnnotation] {
        var positions: [PositionedAnnotation] = []
        let minSpacing: CGFloat = 80 // Minimum spacing between annotations
        let verticalStep: CGFloat = 35 // Vertical spacing between overlapping annotations
        let baseOffset: CGFloat = -50 // Start higher to avoid cutoff
        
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
        
        print("Calculated \(positions.count) annotation positions")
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
            .frame(height: plotFrame.height)
            .position(
                x: x,
                y: plotFrame.origin.y + plotFrame.height / 2
            )
    }
    
    private func annotationLabel(for entry: DailyCalories, at x: CGFloat, plotFrame: CGRect, yOffset: CGFloat) -> some View {
        Text(annotationText(for: entry))
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                annotationColor(for: entry).opacity(0.9),
                in: Capsule()
            )
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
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
    
    private var chartContent: some View {
        Chart(vm.entries) { item in
            lineMark(for: item)
            pointMark(for: item)
        }
    }
    
    @ChartContentBuilder
    private func lineMark(for item: DailyCalories) -> some ChartContent {
        LineMark(
            x: .value("Date", item.date),
            y: .value("Calories", item.calories)
        )
        .interpolationMethod(.monotone)
        .foregroundStyle(.blue)
    }
    
    @ChartContentBuilder
    private func pointMark(for item: DailyCalories) -> some ChartContent {
        PointMark(
            x: .value("Date", item.date),
            y: .value("Calories", item.calories)
        )
        .foregroundStyle(pointColor(for: item))
        .symbolSize(40)
        .symbol(pointSymbol(for: item))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Annotated Chart")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Key events marked with annotations")
                .font(.caption)
                .foregroundColor(.secondary)
            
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
            .frame(height: 280)
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom, 10)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            
            // Legend
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(.blue)
                        .frame(width: 8, height: 8)
                    Text("Normal Day")
                        .font(.caption)
                }
                
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(.green)
                        .frame(width: 8, height: 8)
                    Text("Workout")
                        .font(.caption)
                }
                
                HStack(spacing: 6) {
                    Diamond()
                        .fill(.orange)
                        .frame(width: 8, height: 8)
                    Text("Cheat Day")
                        .font(.caption)
                }
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    AnnotationChartView()
}
