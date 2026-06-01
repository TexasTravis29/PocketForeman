//
//  HomeView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import SwiftUI
import Combine

// MARK: - Home View
struct HomeView: View {
    @EnvironmentObject var historyViewModel: HistoryViewModel
    @State private var showHistory = false
    @State private var showHelp = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Quick Stats
                    quickStatsSection
                    
                    // Category Grid
                    categoryGrid
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Pocket Foreman")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showHelp = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .imageScale(.large)
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView()
            }
            .sheet(isPresented: $showHelp) {
                HelpView()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What do you need help with?")
                .font(.title2.weight(.semibold))
                .foregroundColor(.primary)
            
            Text("Select a diagnostic category to get AI-powered assistance")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        HStack(spacing: 12) {
            Button {
                showHistory = true
            } label: {
                StatCard(
                    icon: "doc.text.magnifyingglass",
                    value: "\(historyViewModel.sessions.count)",
                    label: "Diagnostics",
                    color: .blue
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())

            Button {
                showHistory = true
            } label: {
                StatCard(
                    icon: "calendar",
                    value: todayCount,
                    label: "Today",
                    color: .green
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    private var todayCount: String {
        let today = Calendar.current.startOfDay(for: Date())
        let count = historyViewModel.sessions.filter {
            Calendar.current.isDate($0.timestamp, inSameDayAs: today)
        }.count
        return "\(count)"
    }
    
    // MARK: - Category Grid
    private var categoryGrid: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(DiagnosticCategory.allCases) { category in
                NavigationLink {
                    QuestionnaireView(category: category)
                } label: {
                    CategoryCard(category: category)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.primary)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    let category: DiagnosticCategory
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: category.icon)
                .font(.system(size: 32))
                .foregroundColor(category.color)
                .frame(width: 64, height: 64)
                .background(category.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            Text(category.rawValue)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject(HistoryViewModel())
}
