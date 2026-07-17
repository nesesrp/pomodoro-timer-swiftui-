import SwiftUI
import Charts

struct StatisticsView: View {
    let history: PomodoroHistory
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language
    @State private var range: Range = .daily

    private enum Range: CaseIterable {
        case daily
        case weekly
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(L10n.string(.statisticsTitle, language: language))
                .font(.title2)
                .bold()

            Picker(L10n.string(.statisticsTitle, language: language), selection: $range) {
                Text(L10n.string(.dailyRange, language: language)).tag(Range.daily)
                Text(L10n.string(.weeklyRange, language: language)).tag(Range.weekly)
            }
            .labelsHidden()
            .pickerStyle(.segmented)

            Group {
                switch range {
                case .daily: dailyChart
                case .weekly: weeklyChart
                }
            }
            .frame(height: 220)

            Button(L10n.string(.close, language: language)) { dismiss() }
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
