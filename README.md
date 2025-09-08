# SwiftUI Charts - Comprehensive Calorie Tracker Dashboard

A comprehensive iOS app demonstrating SwiftUI Charts with practical data visualization patterns. This app showcases different chart types, interactions, and advanced features for tracking daily calorie intake with detailed explanations of how each component works.

## Features

### 📊 Chart Types
- **Minimal Chart**: Basic line chart with daily calorie tracking
- **Interactive Chart**: Tap and drag to inspect specific data points with rule marks
- **Annotated Chart**: Key events (workouts, cheat days) marked with annotations
- **Area + Line Combo**: Combined area and line chart for better visual context
- **Dashboard**: Comprehensive view with threshold bands, summary statistics, and all features

### 🎯 Key Features
- Interactive rule marks for data inspection
- Annotated key events (workouts, cheat days)
- Threshold bands for daily calorie goals
- Summary cards with statistics
- Responsive design with proper navigation
- Realistic sample data with patterns

### 📱 Requirements
- iOS 17.0+
- Xcode 15.4+
- SwiftUI
- Charts framework

## Project Structure

```
SwiftUiCharts/
├── Models/
│   ├── CalorieData.swift          # Data models and enums
│   └── ChartTypes.swift           # Chart-specific types
├── ViewModels/
│   └── ChartViewModel.swift       # Business logic and data management
├── Views/
│   ├── Charts/
│   │   ├── MinimalChartView.swift
│   │   ├── InteractiveChartView.swift
│   │   ├── AnnotationChartView.swift
│   │   ├── AreaLineComboView.swift
│   │   └── DashboardView.swift
│   └── MainView.swift             # Navigation and chart selection
└── ContentView.swift              # Main entry point
```

## SwiftUI Charts Framework Deep Dive

SwiftUI Charts is Apple's declarative charting framework introduced in iOS 16. It provides a powerful and flexible way to create data visualizations with minimal code. The framework uses a declarative approach where you describe what you want to display rather than how to draw it.

### Core Concepts

1. **Chart**: The main container that holds chart content
2. **ChartContent**: Individual elements like LineMark, AreaMark, PointMark, etc.
3. **ChartProxy**: Provides access to chart geometry and data conversion
4. **AxisMarks**: Define how axes are displayed and labeled
5. **ChartOverlay**: Allows custom overlays and interactions
6. **ChartContentBuilder**: Enables multiple chart elements in a single function

## Detailed Chart Implementations

### 1. Minimal Chart (`MinimalChartView.swift`)

**Purpose**: Demonstrates the most basic chart implementation with line and point marks.

**Architecture Overview**:
- Uses `@StateObject` to manage the `ChartViewModel`
- Implements basic line and point marks
- Shows fundamental axis configuration
- Demonstrates interpolation methods

**Key SwiftUI Charts Methods Used**:

```swift
// Chart container - the main wrapper for all chart content
Chart(vm.entries) { item in
    // Line mark for connecting data points
    LineMark(
        x: .value("Date", item.date),        // Maps date property to X-axis
        y: .value("Calories", item.calories) // Maps calories property to Y-axis
    )
    .interpolationMethod(.monotone)  // Smooth curve interpolation
    .foregroundStyle(.blue)          // Sets line color
    
    // Point mark for individual data points
    PointMark(
        x: .value("Date", item.date),
        y: .value("Calories", item.calories)
    )
    .foregroundStyle(.blue)          // Sets point color
    .symbolSize(30)                  // Size of data point symbols
}
```

**How It Works**:
- **Chart Container**: The `Chart` view takes an array of data (`vm.entries`) and a closure that defines how to render each item
- **LineMark**: Creates a continuous line connecting all data points
  - `interpolationMethod(.monotone)` creates smooth curves between points using monotonic cubic interpolation
  - This prevents overshooting and creates visually appealing curves
- **PointMark**: Adds visible markers at each data point
  - `symbolSize(30)` controls the size of point markers in points
  - Default symbol is a circle
- **Value Mapping**: The `.value()` method maps data properties to chart dimensions
  - First parameter is the label (used for accessibility)
  - Second parameter is the actual data value

**Axis Configuration Deep Dive**:
```swift
.chartXAxis {
    AxisMarks(values: .stride(by: .day, count: 1)) { value in
        AxisGridLine()  // Vertical grid lines
        AxisValueLabel(format: .dateTime.weekday(.abbreviated))  // Day labels
    }
}
.chartYAxis {
    AxisMarks { value in
        AxisGridLine()  // Horizontal grid lines
        AxisValueLabel {
            if let calories = value.as(Double.self) {
                Text("\(Int(calories))")  // Custom calorie labels
            }
        }
    }
}
```

**Axis Configuration Explained**:
- **X-Axis**: 
  - `values: .stride(by: .day, count: 1)` creates marks every day
  - `AxisGridLine()` draws vertical grid lines
  - `AxisValueLabel` formats dates as abbreviated weekdays
- **Y-Axis**:
  - `AxisMarks` without parameters uses automatic spacing
  - `AxisGridLine()` draws horizontal grid lines
  - `AxisValueLabel` converts values to integers for cleaner display

### 2. Interactive Chart (`InteractiveChartView.swift`)

**Purpose**: Demonstrates user interaction with charts using gestures and overlays.

**Architecture Overview**:
- Implements touch and drag gestures for data point selection
- Uses `ChartProxy` for coordinate conversion
- Shows visual feedback with rule marks
- Demonstrates state management for selected items

**Key SwiftUI Charts Methods Used**:

```swift
// Interactive overlay with drag gesture
.chartOverlay { proxy in
    GeometryReader { geo in
        Rectangle()
            .fill(.clear)                    // Transparent overlay
            .contentShape(Rectangle())       // Makes entire area tappable
            .gesture(
                DragGesture(minimumDistance: 0)  // Allows immediate response
                    .onChanged { value in
                        if let plotFrame = proxy.plotFrame {
                            // Convert screen coordinates to chart coordinates
                            let location = CGPoint(
                                x: value.location.x - geo[plotFrame].origin.x,
                                y: 0
                            )
                            
                            // Convert screen position to data value
                            if let date: Date = proxy.value(atX: location.x) {
                                // Find closest data point
                                let selected = vm.entries.min { entry1, entry2 in
                                    abs(entry1.date.timeIntervalSince(date)) < 
                                    abs(entry2.date.timeIntervalSince(date))
                                }
                                vm.selectEntry(selected)  // Update selection
                            }
                        }
                    }
            )
    }
}
```

**How It Works**:
- **Chart Overlay**: `chartOverlay` provides a transparent overlay for user interaction
  - The overlay sits on top of the chart but doesn't interfere with chart rendering
- **GeometryReader**: Provides access to view geometry for coordinate calculations
- **Plot Frame**: `proxy.plotFrame` gives the chart's drawing area coordinates
  - This excludes axes, labels, and padding
- **Coordinate Conversion**: 
  - `proxy.value(atX:)` converts screen coordinates to data values
  - `proxy.position(forX:)` converts data values to screen coordinates
- **Gesture Handling**: 
  - `DragGesture(minimumDistance: 0)` allows immediate response to touch
  - `contentShape(Rectangle())` makes the entire overlay area tappable
- **Data Point Selection**: 
  - Finds the closest data point to the touch location
  - Updates the view model's selected entry

**Visual Feedback Implementation**:
```swift
// Rule mark for selected data point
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
```

**Visual Feedback Explained**:
- **Rule Mark**: A vertical line that follows the selected data point
- **Position Calculation**: Uses `proxy.position(forX:)` to get the exact X position
- **Dynamic Updates**: The rule mark automatically updates when selection changes
- **Conditional Rendering**: Only shows when a data point is selected

### 3. Annotated Chart (`AnnotationChartView.swift`)

**Purpose**: Shows how to add custom annotations and overlays to highlight specific data points.

**Architecture Overview**:
- Filters data to find entries requiring annotations
- Calculates positions to prevent overlapping
- Creates custom annotation views with labels and lines
- Implements collision detection for annotation positioning

**Key SwiftUI Charts Methods Used**:

```swift
// Custom annotation overlay
.chartOverlay { proxy in
    GeometryReader { geo in
        // Filter entries that need annotations
        let annotatedEntries = vm.entries.filter { $0.isCheatDay || $0.hasWorkout }
        
        // Calculate positions to prevent overlaps
        let positionedAnnotations = calculateAnnotationPositions(
            entries: annotatedEntries, 
            proxy: proxy, 
            geo: geo
        )
        
        // Render each annotation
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
```

**How It Works**:
- **Data Filtering**: Identifies entries that need annotations (cheat days and workout days)
- **Position Calculation**: `calculateAnnotationPositions` prevents overlapping annotations
- **Coordinate Conversion**: `proxy.position(forX:)` converts data values to screen coordinates
- **Custom Views**: `annotationView` creates visual markers above data points
- **Collision Detection**: Ensures annotations don't overlap by calculating vertical offsets

**Annotation Positioning Logic Deep Dive**:
```swift
private func calculateAnnotationPositions(
    entries: [DailyCalories], 
    proxy: ChartProxy, 
    geo: GeometryProxy
) -> [PositionedAnnotation] {
    var positions: [PositionedAnnotation] = []
    let minSpacing: CGFloat = 80      // Minimum spacing between annotations
    let verticalStep: CGFloat = 35    // Vertical spacing for overlapping annotations
    let baseOffset: CGFloat = -50     // Start higher to avoid cutoff
    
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
```

**Positioning Algorithm Explained**:
- **Sorting**: Processes entries in chronological order for consistent positioning
- **Collision Detection**: Checks distance between annotations
- **Level System**: When annotations are too close, they're stacked vertically
- **Spacing Parameters**: 
  - `minSpacing`: Minimum horizontal distance between annotations
  - `verticalStep`: Vertical spacing between stacked annotations
  - `baseOffset`: Starting vertical position above the chart

**Custom Annotation Views**:
```swift
private func annotationView(
    for entry: DailyCalories, 
    at x: CGFloat, 
    plotFrame: CGRect, 
    yOffset: CGFloat
) -> some View {
    ZStack(alignment: .top) {
        // Vertical line connecting to data point
        verticalLine(for: entry, at: x, plotFrame: plotFrame)
        
        // Annotation label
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

private func annotationLabel(
    for entry: DailyCalories, 
    at x: CGFloat, 
    plotFrame: CGRect, 
    yOffset: CGFloat
) -> some View {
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
```

**Annotation View Components**:
- **Vertical Line**: Connects the annotation to the data point
- **Label**: Text with background, padding, and shadow for visibility
- **Positioning**: Uses offset to position relative to chart center
- **Styling**: Color-coded based on annotation type (cheat day vs workout)

### 4. Area + Line Combo Chart (`AreaLineComboView.swift`)

**Purpose**: Demonstrates combining multiple chart elements for richer visualizations.

**Architecture Overview**:
- Layers multiple chart elements (area, line, points)
- Uses gradients for visual appeal
- Demonstrates chart element ordering
- Shows how to combine different mark types

**Key SwiftUI Charts Methods Used**:

```swift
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
```

**How It Works**:
- **Element Layering**: Chart elements are rendered in order (area first, then line, then points)
- **AreaMark**: Creates a filled area under the line for visual weight
  - `linearGradient` creates a gradient fill from opaque to transparent
  - Provides visual context and makes trends more apparent
- **LineMark**: Provides precise line tracking with custom line width
  - `lineStyle(.init(lineWidth: 3))` sets a thicker line for better visibility
- **PointMark**: Adds individual data point markers
  - `symbolSize(25)` makes points smaller than the line width
- **Visual Hierarchy**: The combination creates depth and makes data easier to read

**Gradient Implementation**:
```swift
.foregroundStyle(.linearGradient(
    colors: [.blue.opacity(0.3), .blue.opacity(0.1), .clear],
    startPoint: .top,
    endPoint: .bottom
))
```

**Gradient Explained**:
- **Color Array**: Three colors creating a fade effect
- **Opacity Levels**: Starts at 30% opacity, fades to 10%, then to clear
- **Direction**: Top to bottom gradient
- **Visual Effect**: Creates a natural fade that doesn't interfere with the line

### 5. Dashboard Chart (`DashboardView.swift`)

**Purpose**: Comprehensive chart with all features including threshold bands, summary statistics, and complex interactions.

**Architecture Overview**:
- Combines multiple chart elements using `@ChartContentBuilder`
- Implements dynamic styling based on data values
- Shows threshold bands and goal lines
- Includes summary statistics and legends
- Demonstrates complex state management

**Key SwiftUI Charts Methods Used**:

```swift
// Threshold band with goal line
@ChartContentBuilder
private func thresholdBand() -> some ChartContent {
    // Goal line using RuleMark
    RuleMark(y: .value("Goal", vm.calorieGoal.dailyTarget))
        .foregroundStyle(.green)
        .lineStyle(.init(lineWidth: 1.5, dash: [5, 5]))
    
    // Goal band background
    RectangleMark(
        xStart: .value("Date", vm.entries.first?.date ?? Date()),
        xEnd: .value("Date", vm.entries.last?.date ?? Date()),
        yStart: .value("Goal", vm.calorieGoal.dailyTarget - 50),
        yEnd: .value("Goal", vm.calorieGoal.dailyTarget + 50)
    )
    .foregroundStyle(.green.opacity(0.1))
}
```

**How It Works**:
- **ChartContentBuilder**: Allows multiple chart elements in one function
- **RuleMark**: Creates horizontal reference lines (goal line)
  - `lineStyle(.init(lineWidth: 1.5, dash: [5, 5]))` creates a dashed line
- **RectangleMark**: Creates background bands for goal ranges
  - Spans the entire chart width
  - Creates a visual target zone
- **Dynamic Styling**: Colors and styles change based on data values

**Dynamic Point Styling Implementation**:
```swift
@ChartContentBuilder
private func pointMark(for item: DailyCalories) -> some ChartContent {
    PointMark(
        x: .value("Date", item.date),
        y: .value("Calories", item.calories)
    )
    .foregroundStyle(pointColor(for: item))  // Dynamic color based on data
    .symbolSize(35)
    .symbol(pointSymbol(for: item))  // Dynamic symbol based on data
}

private func pointColor(for item: DailyCalories) -> Color {
    if item.calories > vm.calorieGoal.dailyTarget {
        return .red      // Over goal
    } else if item.isCheatDay {
        return .orange   // Cheat day
    } else if item.hasWorkout {
        return .green    // Workout day
    } else {
        return .blue     // Normal day
    }
}

private func pointSymbol(for item: DailyCalories) -> some ChartSymbolShape {
    if item.isCheatDay {
        return .diamond  // Diamond for cheat days
    } else if item.hasWorkout {
        return .square   // Square for workout days
    } else {
        return .circle   // Circle for normal days
    }
}
```

**Dynamic Styling Explained**:
- **Color Logic**: Different colors based on data characteristics
  - Red: Over calorie goal
  - Orange: Cheat days
  - Green: Workout days
  - Blue: Normal days
- **Symbol Logic**: Different shapes for different day types
  - Diamond: Cheat days
  - Square: Workout days
  - Circle: Normal days
- **Visual Encoding**: Uses both color and shape to convey information

**Summary Statistics Implementation**:
```swift
// Summary cards with statistics
HStack(spacing: 12) {
    StatCard(
        title: "Average",
        value: "\(Int(vm.averageCalories))",
        color: .blue
    )
    
    StatCard(
        title: "Over Goal",
        value: "\(vm.daysOverGoal)",
        color: .red
    )
    
    StatCard(
        title: "Workouts",
        value: "\(vm.workoutDays)",
        color: .green
    )
    
    StatCard(
        title: "Cheat Days",
        value: "\(vm.cheatDays)",
        color: .orange
    )
}
```

## Data Models Deep Dive

### DailyCalories
```swift
struct DailyCalories: Identifiable {
    let id = UUID()                    // Unique identifier for SwiftUI
    let date: Date                     // Date of the entry
    let calories: Double               // Calorie count
    let isCheatDay: Bool              // Flag for cheat days
    let hasWorkout: Bool              // Flag for workout days
    
    init(date: Date, calories: Double, isCheatDay: Bool = false, hasWorkout: Bool = false) {
        self.date = date
        self.calories = calories
        self.isCheatDay = isCheatDay
        self.hasWorkout = hasWorkout
    }
}
```

**Model Features**:
- **Identifiable**: Required for SwiftUI Charts and ForEach loops
- **Default Values**: Provides sensible defaults for optional flags
- **Immutable**: All properties are let constants for data integrity

### CalorieGoal
```swift
struct CalorieGoal {
    let dailyTarget: Double            // Daily calorie target
    let weeklyTarget: Double           // Weekly calorie target
    
    static let defaultGoal = CalorieGoal(dailyTarget: 2200, weeklyTarget: 15400)
}
```

**Goal Management**:
- **Static Default**: Provides a sensible default goal
- **Flexible Targets**: Supports both daily and weekly goals
- **Type Safety**: Uses Double for precise calculations

### PositionedAnnotation
```swift
struct PositionedAnnotation {
    let entry: DailyCalories           // The data entry
    let x: CGFloat                     // X position in chart coordinates
    let yOffset: CGFloat               // Y offset for collision avoidance
}
```

**Annotation Positioning**:
- **Data Reference**: Links to the original data entry
- **Screen Coordinates**: Stores calculated screen positions
- **Collision Avoidance**: Y offset prevents overlapping annotations

## ChartViewModel Deep Dive

The `ChartViewModel` manages all chart data and business logic:

```swift
@MainActor
final class ChartViewModel: ObservableObject {
    @Published var entries: [DailyCalories] = []           // Chart data
    @Published var selectedEntry: DailyCalories?           // Currently selected entry
    @Published var calorieGoal = CalorieGoal.defaultGoal   // User's calorie goal
    
    init() {
        generateSampleData()  // Create realistic sample data
    }
    
    // Computed properties for statistics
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
```

**ViewModel Features**:
- **@MainActor**: Ensures UI updates happen on the main thread
- **@Published**: Automatically triggers UI updates when data changes
- **Computed Properties**: Calculate statistics on-demand
- **Sample Data**: Generates realistic data for demonstration

**Sample Data Generation**:
```swift
func generateSampleData() {
    let calendar = Calendar.current
    let start = calendar.date(byAdding: .day, value: -14, to: Date())!
    
    entries = (0..<15).compactMap { offset in
        let date = calendar.date(byAdding: .day, value: offset, to: start)!
        
        // Create realistic calorie patterns
        let baseCalories: Double
        let isCheatDay: Bool
        let hasWorkout: Bool
        
        // Simulate patterns based on day of week
        switch offset % 7 {
        case 0: // Sunday - cheat day
            baseCalories = Double.random(in: 2800...3200)
            isCheatDay = true
            hasWorkout = false
        case 1: // Monday - workout day
            baseCalories = Double.random(in: 2000...2400)
            isCheatDay = false
            hasWorkout = true
        // ... more patterns
        }
        
        return DailyCalories(
            date: date,
            calories: baseCalories,
            isCheatDay: isCheatDay,
            hasWorkout: hasWorkout
        )
    }
}
```

**Data Generation Features**:
- **Realistic Patterns**: Simulates real-world calorie patterns
- **Day-of-Week Logic**: Different patterns for different days
- **Random Variation**: Adds realistic randomness within ranges
- **Special Events**: Creates cheat days and workout days

## SwiftUI Charts Best Practices

### 1. Performance Optimization
- **Data Limits**: Limit data points to 2,000-3,000 per series for optimal performance
- **Data Aggregation**: Use data aggregation for longer time periods
- **Lazy Loading**: Consider using `LazyVStack` for multiple charts
- **Memory Management**: Use `@StateObject` for view models to prevent unnecessary re-creation

### 2. Accessibility
- **Meaningful Labels**: Provide meaningful chart titles and descriptions
- **Semantic Colors**: Use semantic colors that work with accessibility settings
- **Data Tables**: Include data tables for screen readers when appropriate
- **VoiceOver Support**: Ensure charts are accessible to VoiceOver users

### 3. Responsive Design
- **Relative Sizing**: Use relative sizing for chart elements
- **Device Testing**: Test on different device sizes and orientations
- **GeometryReader**: Consider using `GeometryReader` for adaptive layouts
- **Dynamic Type**: Support Dynamic Type for text elements

### 4. Data Visualization Principles
- **Appropriate Chart Types**: Choose appropriate chart types for your data
- **Consistent Colors**: Use consistent color schemes across related charts
- **Clear Legends**: Provide clear legends and axis labels
- **Avoid Chartjunk**: Avoid unnecessary decorative elements

## Common SwiftUI Charts Patterns

### 1. Multi-Series Charts
```swift
Chart {
    ForEach(series1) { item in
        LineMark(x: .value("Date", item.date), y: .value("Value", item.value))
            .foregroundStyle(.blue)
    }
    
    ForEach(series2) { item in
        LineMark(x: .value("Date", item.date), y: .value("Value", item.value))
            .foregroundStyle(.red)
    }
}
```

### 2. Conditional Styling
```swift
PointMark(x: .value("Date", item.date), y: .value("Value", item.value))
    .foregroundStyle(item.isSpecial ? .red : .blue)
    .symbol(item.isSpecial ? .diamond : .circle)
```

### 3. Custom Interpolation
```swift
LineMark(x: .value("Date", item.date), y: .value("Value", item.value))
    .interpolationMethod(.catmullRom)  // Smooth curves
    .interpolationMethod(.linear)      // Straight lines
    .interpolationMethod(.stepCenter)  // Step function
```

### 4. Axis Customization
```swift
.chartXAxis {
    AxisMarks(values: .stride(by: .hour, count: 2)) { value in
        AxisGridLine()
        AxisValueLabel(format: .dateTime.hour())
    }
}
```

### 5. Chart Overlay Patterns
```swift
.chartOverlay { proxy in
    GeometryReader { geo in
        // Custom overlay content
        Rectangle()
            .fill(.clear)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        // Handle gesture
                    }
            )
    }
}
```

## Performance Notes

- **Sample Data**: Limited to 15 days for optimal performance
- **Production Apps**: Consider aggregating data for longer time periods
- **Data Points**: Charts perform best with ≤ 2-3K data points per series
- **View Models**: Use `@StateObject` for view models to prevent unnecessary re-creation
- **Memory Management**: Ensure proper cleanup in view models and use weak references

## Troubleshooting Common Issues

### 1. X-Axis Label Alignment
**Problem**: Labels not aligned with grid lines
**Solution**: Use `values: .stride(by: .day, count: 1)` for daily data

### 2. Performance Issues
**Problem**: Charts rendering slowly with large datasets
**Solution**: Implement data aggregation or pagination

### 3. Gesture Conflicts
**Problem**: Chart gestures interfering with scroll views
**Solution**: Use `simultaneousGesture` or adjust gesture priorities

### 4. Memory Leaks
**Problem**: Charts not releasing memory properly
**Solution**: Ensure proper cleanup in view model and use weak references

### 5. Annotation Overlapping
**Problem**: Annotations overlapping each other
**Solution**: Implement collision detection and vertical stacking

### 6. Coordinate Conversion Issues
**Problem**: Touch coordinates not matching chart data
**Solution**: Use `proxy.plotFrame` and `geo[plotFrame]` for accurate conversion

## Future Enhancements

- **HealthKit Integration**: Real calorie data from HealthKit
- **Dual Series Comparison**: Calories vs workouts comparison
- **Export Functionality**: Image export with ImageRenderer
- **Custom Goal Setting**: User-configurable goals
- **Data Persistence**: Core Data integration
- **Animation and Transitions**: Smooth transitions between chart states
- **Custom Themes**: User-selectable chart themes and styling
- **Real-time Updates**: Live data updates and animations
- **Accessibility Improvements**: Enhanced VoiceOver support
- **Internationalization**: Multi-language support

## Based on Medium Article

This implementation is based on the Medium article: "Practical Data Visualization with SwiftUI Charts: Patterns and Pitfalls" by Sanjay Nelagadde.

## License

This project is for educational purposes and demonstrates SwiftUI Charts best practices.