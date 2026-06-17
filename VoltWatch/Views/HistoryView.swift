//
//  HistoryView.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI
import Charts

struct HistoryView: View {
    @Bindable var viewModel: HistoryViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    timeRangePicker
                    summaryCards
                    chartSection
                    recordsList
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(backgroundGradient)
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        withAnimation { viewModel.clearAllRecords() }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.red.opacity(0.8))
                    }
                }
            }
            .onAppear {
                viewModel.fetchRecords()
            }
            .onChange(of: viewModel.selectedTimeRange) { _, _ in
                viewModel.fetchRecords()
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(.systemBackground), Color(.systemGray6).opacity(0.5)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var timeRangePicker: some View {
        HStack(spacing: 0) {
            ForEach(HistoryViewModel.TimeRange.allCases) { range in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.selectedTimeRange = range
                    }
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(viewModel.selectedTimeRange == range ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.selectedTimeRange == range
                            ? Capsule().fill(
                                LinearGradient(
                                    colors: [
                                        Color(hue: 0.55, saturation: 0.7, brightness: 0.85),
                                        Color(hue: 0.65, saturation: 0.65, brightness: 0.75)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            : nil
                        )
                }
            }
        }
        .padding(4)
        .background(Capsule().fill(Color(.systemGray5)))
    }

    private var summaryCards: some View {
        HStack(spacing: 12) {
            SummaryCard(
                title: "Average",
                value: viewModel.records.isEmpty ? "--" : "\(Int(round(viewModel.averageLevel * 100)))%",
                icon: "chart.bar.fill",
                color: .blue
            )
            SummaryCard(
                title: "Min",
                value: viewModel.records.isEmpty ? "--" : "\(Int(round(viewModel.minLevel * 100)))%",
                icon: "arrow.down.circle.fill",
                color: .red
            )
            SummaryCard(
                title: "Max",
                value: viewModel.records.isEmpty ? "--" : "\(Int(round(viewModel.maxLevel * 100)))%",
                icon: "arrow.up.circle.fill",
                color: .green
            )
        }
    }

    @ViewBuilder
    private var chartSection: some View {
        if viewModel.chartRecords.count >= 2 {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Battery Level Over Time")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                    Spacer()
                    Text("\(viewModel.records.count) points")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.tertiary)
                }

                Chart(viewModel.chartRecords) { record in
                    LineMark(
                        x: .value("Time", record.timestamp),
                        y: .value("Level", Double(record.level * 100))
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hue: 0.35, saturation: 0.75, brightness: 0.85),
                                Color(hue: 0.55, saturation: 0.7, brightness: 0.85)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 2.5))

                    AreaMark(
                        x: .value("Time", record.timestamp),
                        y: .value("Level", Double(record.level * 100))
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hue: 0.35, saturation: 0.5, brightness: 0.85).opacity(0.3),
                                Color(hue: 0.55, saturation: 0.5, brightness: 0.85).opacity(0.05)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(position: .leading, values: [0, 25, 50, 75, 100]) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color(.systemGray4))
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text("\(intValue)%")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color(.systemGray5))
                        AxisValueLabel(format: xAxisDateFormat)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 200)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
            )
        } else if !viewModel.records.isEmpty {
            Text("Chart requires at least 2 data points. Keep tracking!")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.ultraThinMaterial)
                )
        }
    }

    private var xAxisDateFormat: Date.FormatStyle {
        switch viewModel.selectedTimeRange {
        case .hour:
            return .dateTime.hour().minute()
        case .day:
            return .dateTime.hour()
        case .week:
            return .dateTime.weekday(.abbreviated)
        case .all:
            return .dateTime.month(.abbreviated).day()
        }
    }

    private var recordsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Log Entries")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                Text("\(viewModel.records.count) records")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            if viewModel.records.isEmpty {
                emptyState
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.records) { record in
                        RecordRow(record: record)
                            .transition(.opacity)
                    }
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        )
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.downtrend.xyaxis")
                .font(.system(size: 40))
                .foregroundStyle(.secondary.opacity(0.5))

            Text("No data yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("Battery levels are logged every 15 minutes and when charging state changes.")
                .font(.system(size: 13))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        )
    }
}

struct RecordRow: View {
    let record: BatteryRecord

    private var levelColor: Color {
        switch record.level {
        case 0..<0.15: return .red
        case 0.15..<0.30: return .orange
        default: return .green
        }
    }

    private var stateIcon: String {
        switch record.state {
        case "Charging": return "bolt.fill"
        case "Fully Charged": return "battery.100.bolt"
        case "On Battery": return "minus.plus.batteryblock"
        default: return "questionmark.circle"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(levelColor.opacity(0.15))
                    .frame(width: 40, height: 40)

                Text("\(Int(round(record.level * 100)))")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(levelColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("\(Int(round(record.level * 100)))%")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))

                HStack(spacing: 4) {
                    Image(systemName: stateIcon)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    Text(record.state)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(record.timestamp, format: .dateTime.hour().minute())
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary.opacity(0.7))

                Text(record.timestamp, format: .dateTime.month(.abbreviated).day())
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(Color.clear)
        .overlay(
            Rectangle()
                .fill(Color(.systemGray5).opacity(0.5))
                .frame(height: 0.5),
            alignment: .bottom
        )
    }
}
