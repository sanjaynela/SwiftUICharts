//
//  MainView.swift
//  SwiftUiCharts
//
//  Created by Sanjay Nelagadde on 9/7/25.
//

import SwiftUI

struct MainView: View {
    @State private var selectedChart: ChartType = .dashboard
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Chart Type Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ChartType.allCases, id: \.self) { chartType in
                            Button(action: {
                                selectedChart = chartType
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: chartType.icon)
                                        .font(.caption)
                                    Text(chartType.rawValue)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    selectedChart == chartType ? 
                                    Color.accentColor : Color(.systemGray5)
                                )
                                .foregroundColor(
                                    selectedChart == chartType ? 
                                    .white : .primary
                                )
                                .cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 8)
                
                // Chart Content
                ScrollView {
                    LazyVStack {
                        switch selectedChart {
                        case .minimal:
                            MinimalChartView()
                        case .interactive:
                            InteractiveChartView()
                        case .annotated:
                            AnnotationChartView()
                        case .areaLine:
                            AreaLineComboView()
                        case .dashboard:
                            DashboardView()
                        }
                    }
                }
            }
            .navigationTitle("SwiftUI Charts")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    MainView()
}
