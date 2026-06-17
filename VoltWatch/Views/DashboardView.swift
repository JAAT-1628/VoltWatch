//
//  DashboardView.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI

struct DashboardView: View {
    @Bindable var viewModel: DashboardViewModel
    @State private var showingAlertSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    batteryRingSection
                    statsCardsSection
                    chargingEstimateSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6).opacity(0.5)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("VoltWatch")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var batteryRingSection: some View {
        VStack(spacing: 0) {
            BatteryRingView(
                level: viewModel.currentLevel,
                state: viewModel.currentStateDescription,
                isCharging: viewModel.isCharging
            )
            .padding(.vertical, 22)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, y: 6)
        )
    }

    private var statsCardsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 14),
            GridItem(.flexible(), spacing: 14)
        ], spacing: 14) {
            StatCard(
                icon: "battery.100",
                title: "Level",
                value: "\(Int(round(viewModel.currentLevel * 100)))%",
                color: batteryLevelColor
            )

            StatCard(
                icon: stateIconName,
                title: "Status",
                value: viewModel.currentStateDescription,
                color: statusColor
            )

            StatCard(
                icon: "thermometer.medium",
                title: "Health",
                value: "Good",
                color: .mint
            )

            StatCard(
                icon: "bolt.badge.clock",
                title: "Charging",
                value: viewModel.isCharging ? "Active" : "Idle",
                color: .purple
            )
        }
    }

    @ViewBuilder
    private var chargingEstimateSection: some View {
        if viewModel.isCharging {
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.yellow)

                    Text("Charging Speed Estimator")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))

                    Spacer()
                }

                if let estimate = viewModel.estimatedTimeString {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Estimated Time to Full")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.secondary)

                            Text(estimate)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .mint],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        }
                        Spacer()

                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 36))
                            .foregroundStyle(.green.opacity(0.4))
                    }
                } else {
                    Text("Calculating...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
            )
            .transition(.asymmetric(
                insertion: .move(edge: .top).combined(with: .opacity),
                removal: .opacity
            ))
        }
    }

    private var batteryLevelColor: Color {
        switch viewModel.currentLevel {
        case 0..<0.15: return .red
        case 0.15..<0.30: return .orange
        default: return .green
        }
    }

    private var statusColor: Color {
        viewModel.isCharging ? .yellow : .blue
    }

    private var stateIconName: String {
        if viewModel.isCharging { return "bolt.fill" }
        if viewModel.currentLevel >= 1.0 { return "battery.100.bolt" }
        return "minus.plus.batteryblock"
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)

                Text(title)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        )
    }
}
