import SwiftUI
import Charts

struct StatisticsView: View {
    let history: PomodoroHistory
    @Environment(\.dismiss) private var dismiss
    @State private var range: Range = .daily

    private enum Range: String, CaseIterable {
        case daily = "Daily"
        case weekly = "Weekly"
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Statistics")
                .font(.title2)
                .bold()

            Picker("Range", selection: $range) {
                ForEach(Range.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            Group {
                switch range {
                case .daily: dailyChart
                case .weekly: weeklyChart
                }
            }
            .frame(height: 220)

            Button("Close") { dismiss() }
        }
        .padding()
        .frame(width: 360, height: 380)
    }

    private var dailyChart: some View {
        let data = history.dailyCounts(lastDays: 7)
        return Chart(data) { item in
            BarMark(
                x: .value("Day", item.date, unit: .day),
                y: .value("Pomodoros", item.count)
            )
            .foregroundStyle(.red)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(preset: .aligned, values: .automatic(desiredCount: 4))
        }
    }

    private var weeklyChart: some View {
        let data = history.weeklyCounts(lastWeeks: 8)
        return Chart(data) { item in
            BarMark(
                x: .value("Week", item.weekStart, unit: .weekOfYear),
                y: .value("Pomodoros", item.count)
            )
            .foregroundStyle(.orange)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .weekOfYear, count: 2)) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .chartYAxis {
            AxisMarks(preset: .aligned, values: .automatic(desiredCount: 4))
        }
    }
}
