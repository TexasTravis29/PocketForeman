//
//  HistoryViewModel.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import Foundation
import SwiftUI
import Combine

// MARK: - History ViewModel
@MainActor
class HistoryViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var sessions: [DiagnosticSession] = []
    @Published var selectedSession: DiagnosticSession?
    @Published var searchText = ""
    @Published var selectedCategory: DiagnosticCategory?
    
    // MARK: - Computed Properties
    var filteredSessions: [DiagnosticSession] {
        var filtered = sessions
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { session in
                session.vehicleInfo.localizedCaseInsensitiveContains(searchText) ||
                session.aiResponse.localizedCaseInsensitiveContains(searchText) ||
                session.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var groupedSessions: [String: [DiagnosticSession]] {
        Dictionary(grouping: filteredSessions) { session in
            let calendar = Calendar.current
            if calendar.isDateInToday(session.timestamp) {
                return "Today"
            } else if calendar.isDateInYesterday(session.timestamp) {
                return "Yesterday"
            } else if calendar.isDate(session.timestamp, equalTo: Date(), toGranularity: .weekOfYear) {
                return "This Week"
            } else if calendar.isDate(session.timestamp, equalTo: Date(), toGranularity: .month) {
                return "This Month"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMMM yyyy"
                return formatter.string(from: session.timestamp)
            }
        }
    }
    
    var sortedGroupKeys: [String] {
        let order = ["Today", "Yesterday", "This Week", "This Month"]
        return groupedSessions.keys.sorted { key1, key2 in
            if let index1 = order.firstIndex(of: key1), let index2 = order.firstIndex(of: key2) {
                return index1 < index2
            } else if order.contains(key1) {
                return true
            } else if order.contains(key2) {
                return false
            } else {
                return key1 > key2
            }
        }
    }
    
    // MARK: - Initialization
    init() {
        loadSessions()
    }
    
    // MARK: - Methods
    func loadSessions() {
        sessions = PersistenceService.shared.loadSessions()
    }
    
    func deleteSession(_ session: DiagnosticSession) {
        PersistenceService.shared.deleteSession(id: session.id)
        loadSessions()
    }
    
    func deleteSession(at indexSet: IndexSet, from sessions: [DiagnosticSession]) {
        for index in indexSet {
            let session = sessions[index]
            deleteSession(session)
        }
    }
    
    func clearAllHistory() {
        PersistenceService.shared.clearAllSessions()
        sessions = []
    }
    
    func clearFilter() {
        searchText = ""
        selectedCategory = nil
    }
}