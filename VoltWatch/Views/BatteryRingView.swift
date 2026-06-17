//
//  BatteryRingView.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI

struct BatteryRingView: View {
    let level: Float
    let state: String
    let isCharging: Bool

    @State private var animatedLevel: Float = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var rotationAngle: Double = 0

    private var levelColor: Color {
        switch level {
        case 0..<0.15: return .red
        case 0.15..<0.30: return .orange
        case 0.30..<0.60: return Color(hue: 0.12, saturation: 0.85, brightness: 0.95)
        default: return Color(hue: 0.35, saturation: 0.75, brightness: 0.85)
        }
    }

    private var gradientColors: [Color] {
        switch level {
        case 0..<0.15: return [.red, Color(hue: 0.02, saturation: 0.9, brightness: 0.8)]
        case 0.15..<0.30: return [.orange, Color(hue: 0.08, saturation: 0.85, brightness: 0.9)]
        case 0.30..<0.60: return [Color(hue: 0.12, saturation: 0.85, brightness: 0.95), Color(hue: 0.18, saturation: 0.75, brightness: 0.9)]
        default: return [Color(hue: 0.35, saturation: 0.75, brightness: 0.85), Color(hue: 0.45, saturation: 0.65, brightness: 0.8)]
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    Color(.systemGray5),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )

            Circle()
                .trim(from: 0, to: CGFloat(animatedLevel))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: gradientColors + [gradientColors.first ?? .green]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: levelColor.opacity(0.4), radius: 8, x: 0, y: 4)

            VStack(spacing: 6) {
                if isCharging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .scaleEffect(pulseScale)
                }

                Text("\(Int(round(animatedLevel * 100)))%")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(levelColor)
                    .contentTransition(.numericText())

                Text(state)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 220, height: 220)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animatedLevel = level
            }
            if isCharging { startPulse() }
        }
        .onChange(of: level) { _, newValue in
            withAnimation(.easeInOut(duration: 0.8)) {
                animatedLevel = newValue
            }
        }
        .onChange(of: isCharging) { _, charging in
            if charging { startPulse() } else { pulseScale = 1.0 }
        }
    }

    private func startPulse() {
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            pulseScale = 1.25
        }
    }
}
