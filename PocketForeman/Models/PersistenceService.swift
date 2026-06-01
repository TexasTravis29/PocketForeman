//
//  PersistenceService.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import Foundation

// MARK: - Persistence Service
class PersistenceService {
    static let shared = PersistenceService()
    
    private let sessionsKey = "diagnostic_sessions"
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    // MARK: - Save Sessions
    func saveSessions(_ sessions: [DiagnosticSession]) {
        do {
            let data = try JSONEncoder().encode(sessions)
            defaults.set(data, forKey: sessionsKey)
        } catch {
            // Handle save error silently or log appropriately
            #if DEBUG
            print("Failed to save sessions: \(error)")
            #endif
        }
    }
    
    // MARK: - Load Sessions
    func loadSessions() -> [DiagnosticSession] {
        guard let data = defaults.data(forKey: sessionsKey) else {
            return []
        }
        
        do {
            let sessions = try JSONDecoder().decode([DiagnosticSession].self, from: data)
            return sessions.sorted { $0.timestamp > $1.timestamp }
        } catch {
            #if DEBUG
            print("Failed to load sessions: \(error)")
            #endif
            return []
        }
    }
    
    // MARK: - Delete Session
    func deleteSession(id: UUID) {
        var sessions = loadSessions()
        sessions.removeAll { $0.id == id }
        saveSessions(sessions)
    }
    
    // MARK: - Add Session
    func addSession(_ session: DiagnosticSession) {
        var sessions = loadSessions()
        sessions.insert(session, at: 0)
        saveSessions(sessions)
    }
    
    // MARK: - Clear All Sessions
    func clearAllSessions() {
        defaults.removeObject(forKey: sessionsKey)
    }
}