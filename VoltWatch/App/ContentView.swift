//
//  ContentView.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI

struct ContentView: View {
    @State private var dashboardViewModel: DashboardViewModel
    @State private var historyViewModel: HistoryViewModel
    @State private var alertViewModel: AlertViewModel
    
    @State private var selectedTab = 0

    init(factory: ViewModelFactory) {
        _dashboardViewModel = State(wrappedValue: factory.makeDashboardViewModel())
        _historyViewModel = State(wrappedValue: factory.makeHistoryViewModel())
        _alertViewModel = State(wrappedValue: factory.makeAlertViewModel())
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(viewModel: dashboardViewModel)
                .tabItem {
                    Label("Dashboard", systemImage: "bolt.heart.fill")
                }
                .tag(0)

            HistoryView(viewModel: historyViewModel)
                .tabItem {
                    Label("History", systemImage: "chart.xyaxis.line")
                }
                .tag(1)

            AlertSettingsView(viewModel: alertViewModel)
                .tabItem {
                    Label("Alerts", systemImage: "bell.badge.fill")
                }
                .tag(2)
        }
        .tint(Color(hue: 0.75, saturation: 0.6, brightness: 0.85))
    }
}
