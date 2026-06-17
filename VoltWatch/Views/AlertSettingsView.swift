//
//  AlertSettingsView.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI

struct AlertSettingsView: View {
    @Bindable var viewModel: AlertViewModel
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    inputSection
                    currentAlertSection
                    infoSection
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
            .navigationTitle("Alerts")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.loadCurrentTarget()
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.2), Color.indigo.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .indigo],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("Battery Alert")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            Text("Get notified when your battery reaches a specific level")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 8)
    }

    private var inputSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 10) {
                Text("Target Percentage")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 12) {
                    HStack {
                        Image(systemName: "percent")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        TextField("e.g. 80", text: $viewModel.inputText)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .keyboardType(.numberPad)
                            .focused($isInputFocused)
                            .onChange(of: viewModel.inputText) { _, newValue in
                                let digitsOnly = newValue.filter(\.isNumber)
                                viewModel.inputText = String(digitsOnly.prefix(2))
                            }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isInputFocused
                                        ? Color.purple.opacity(0.5)
                                        : Color.clear,
                                        lineWidth: 1.5
                                    )
                            )
                    )

                    Button {
                        isInputFocused = false
                        viewModel.saveTarget()
                    } label: {
                        Text("Set")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .indigo],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                }

                if viewModel.showInvalidInput {
                    Text("Please enter a number between 1 and 100")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.red)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                if viewModel.showSavedConfirmation {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Alert set successfully!")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.green)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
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

    @ViewBuilder
    private var currentAlertSection: some View {
        if let target = viewModel.currentTarget, viewModel.isAlertActive {
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Current Alert")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)

                        HStack(spacing: 6) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(.purple)

                            Text("Notify at \(target)%")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                        }
                    }

                    Spacer()

                    Button {
                        withAnimation(.easeInOut) {
                            viewModel.clearTarget()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.secondary)
                    }
                }

                ProgressView(value: Float(target), total: 100)
                    .tint(
                        LinearGradient(
                            colors: [.purple, .indigo],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.purple.opacity(0.15), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
            )
            .transition(.asymmetric(
                insertion: .scale(scale: 0.95).combined(with: .opacity),
                removal: .opacity
            ))
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(.blue)
                Text("How it works")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }

            VStack(alignment: .leading, spacing: 10) {
                InfoRow(
                    icon: "1.circle.fill",
                    text: "Enter your target battery percentage"
                )
                InfoRow(
                    icon: "2.circle.fill",
                    text: "VoltWatch monitors your battery in real-time"
                )
                InfoRow(
                    icon: "3.circle.fill",
                    text: "Receive a notification when your target is hit"
                )
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        )
    }
}

struct InfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(.blue)
                .frame(width: 24)

            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }
}
