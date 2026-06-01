//
//  HistoryView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import SwiftUI
import Combine
import UIKit

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var viewModel: HistoryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showClearAlert = false
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.sessions.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                if !viewModel.sessions.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            if viewModel.selectedCategory != nil || !viewModel.searchText.isEmpty {
                                Button {
                                    viewModel.clearFilter()
                                } label: {
                                    Label("Clear Filters", systemImage: "xmark.circle")
                                }
                            }
                            
                            Button(role: .destructive) {
                                showClearAlert = true
                            } label: {
                                Label("Clear All History", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search diagnostics")
            .alert("Clear All History?", isPresented: $showClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    viewModel.clearAllHistory()
                }
            } message: {
                Text("This will permanently delete all diagnostic history. This action cannot be undone.")
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("No History Yet")
                .font(.title2.weight(.semibold))
                .foregroundColor(.primary)
            
            Text("Your diagnostic history will appear here after you complete your first analysis.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - History List
    private var historyList: some View {
        VStack(spacing: 0) {
            // Category Filter
            categoryFilterBar
            
            // Sessions List
            List {
                ForEach(viewModel.sortedGroupKeys, id: \.self) { key in
                    if let sessions = viewModel.groupedSessions[key] {
                        Section(key) {
                            ForEach(sessions) { session in
                                NavigationLink {
                                    HistoryDetailView(session: session)
                                } label: {
                                    HistoryRowView(session: session)
                                }
                            }
                            .onDelete { indexSet in
                                viewModel.deleteSession(at: indexSet, from: sessions)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }
    
    // MARK: - Category Filter Bar
    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "All",
                    isSelected: viewModel.selectedCategory == nil,
                    color: .gray
                ) {
                    viewModel.selectedCategory = nil
                }
                
                ForEach(DiagnosticCategory.allCases) { category in
                    FilterChip(
                        title: category.rawValue.components(separatedBy: " ").first ?? category.rawValue,
                        isSelected: viewModel.selectedCategory == category,
                        color: category.color
                    ) {
                        viewModel.selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? color : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - History Row View
struct HistoryRowView: View {
    let session: DiagnosticSession
    
    var body: some View {
        HStack(spacing: 14) {
            // Category Icon
            Image(systemName: session.category.icon)
                .font(.title3)
                .foregroundColor(session.category.color)
                .frame(width: 44, height: 44)
                .background(session.category.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(session.vehicleInfo)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(session.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(session.formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - History Detail View
struct HistoryDetailView: View {
    let session: DiagnosticSession
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Session Info Header
                sessionHeader
                
                // Responses Section
                responsesSection
                
                // AI Response Section
                aiResponseSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Diagnostic Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }
    
    // MARK: - Session Header
    private var sessionHeader: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Image(systemName: session.category.icon)
                    .font(.system(size: 28))
                    .foregroundColor(session.category.color)
                    .frame(width: 56, height: 56)
                    .background(session.category.color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.vehicleInfo)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(session.category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(session.formattedDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Responses Section
    private var responsesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Input")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(session.responses) { response in
                    if !response.answer.isEmpty {
                        if let question = session.category.questions.first(where: { $0.id == response.questionId }) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(question.text)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(response.answer)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                            }
                            
                            if response.id != session.responses.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    // MARK: - AI Response Section
    private var aiResponseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(session.category.color)
                
                Text("AI Diagnosis")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            Text(session.aiResponse)
                .font(.body)
                .foregroundColor(.primary)
                .textSelection(.enabled)
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var shareText: String {
        var text = """
        PocketForeman Assistant - Diagnostic Report
        Vehicle: \(session.vehicleInfo)
        Category: \(session.category.rawValue)
        Date: \(session.formattedDate)
        
        AI Diagnosis:
        \(session.aiResponse)
        """

        // Include non-empty user responses
        let nonEmpty = session.responses.filter { !$0.answer.isEmpty }
        if !nonEmpty.isEmpty {
            text += "\n\nYour Input:\n"
            for r in nonEmpty {
                if let q = session.category.questions.first(where: { $0.id == r.questionId }) {
                    text += "\n- \(q.text)\n\(r.answer)\n"
                }
            }
        }

        return text
    }
}

// MARK: - Preview
#Preview {
    HistoryView()
        .environmentObject(HistoryViewModel())
}
