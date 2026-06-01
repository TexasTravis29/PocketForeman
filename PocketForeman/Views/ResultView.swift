//
//  ResultView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import SwiftUI
import Combine
import UIKit

// MARK: - Result View
struct ResultView: View {
    let category: DiagnosticCategory
    let aiResponse: String
    let onNewDiagnosis: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var followUpText: String = ""
    @State private var isSendingFollowUp: Bool = false
    @State private var followUpError: String?
    @State private var followUpExchanges: [(user: String, ai: String)] = []
    
    @State private var repairFixText: String = ""
    @State private var isGeneratingNotes: Bool = false
    @State private var repairNotes: String? = nil
    @State private var repairNotesError: String? = nil
    @State private var showCopyConfirmation: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                successHeader

                responseCard
                
                followUpSection
                
                repairOrderSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Diagnosis Result")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") {
                    // Call onNewDiagnosis which should handle navigation to root
                    onNewDiagnosis()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }
    
    // MARK: - Success Header
    private var successHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 4) {
                Text("Analysis Complete")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.primary)
                
                Text(category.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Response Card
    private var responseCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title3)
                    .foregroundColor(category.color)
                
                Text("AI Diagnostic Report")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Divider()
            
            // Formatted Response
            Text(formattedResponse)
                .font(.body)
                .foregroundColor(.primary)
                .textSelection(.enabled)
            
            // AI Disclaimer Footer
            Text("AI-generated. Verify with a certified technician.")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 8)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var formattedResponse: AttributedString {
        let attributed = AttributedString(aiResponse)
        
        // Basic markdown-like formatting
        // Bold text between ** **
        // This is a simplified version - for full markdown support, 
        // consider using a markdown parsing library
        
        return attributed
    }
    
    // MARK: - Follow-Up Section
    private var followUpSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                    .foregroundColor(category.color)
                Text("Follow Up")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }

            // Threaded follow-ups
            if !followUpExchanges.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(followUpExchanges.enumerated()), id: \ .offset) { idx, exchange in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.secondary)
                                Text("You")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.secondary)
                            }
                            Text(exchange.user)
                                .font(.body)
                                .foregroundColor(.primary)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            HStack(spacing: 6) {
                                Image(systemName: "brain.head.profile")
                                    .foregroundColor(category.color)
                                Text("Assistant")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.secondary)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(exchange.ai)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .textSelection(.enabled)
                                
                                Text("AI-generated. Verify with a certified technician.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(8)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        if idx != followUpExchanges.count - 1 {
                            Divider().padding(.vertical, 4)
                        }
                    }
                }
            }

            // Composer
            VStack(alignment: .leading, spacing: 8) {
                TextEditor(text: $followUpText)
                    .frame(minHeight: 80)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        Group {
                            if followUpText.isEmpty {
                                Text("Ask a follow-up question or provide new observations...")
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 16)
                            }
                        }, alignment: .topLeading
                    )

                if let error = followUpError {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                    .padding(8)
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    Task { await sendFollowUp() }
                } label: {
                    HStack(spacing: 8) {
                        if isSendingFollowUp {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "paperplane.fill")
                        }
                        Text(isSendingFollowUp ? "Sending..." : "Send Follow Up")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background((!followUpText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSendingFollowUp) ? category.color : Color.gray)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(followUpText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSendingFollowUp)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func sendFollowUp() async {
        followUpError = nil
        isSendingFollowUp = true
        let prompt = followUpText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Build conversational context: original AI answer + prior follow-ups
        var context = aiResponse
        for exchange in followUpExchanges {
            context += "\n\nUser Follow-Up:\n\(exchange.user)\nAssistant Response:\n\(exchange.ai)"
        }
        
        do {
            let response = try await ChatGPTService.shared.sendFollowUp(
                category: category,
                previousAI: context,
                followUp: prompt
            )
            followUpExchanges.append((user: prompt, ai: response))
            followUpText = ""
        } catch {
            followUpError = error.localizedDescription
        }
        
        isSendingFollowUp = false
    }
    
    // MARK: - Repair Order Notes Section
    private var repairOrderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .foregroundColor(category.color)
                Text("Generate Repair Order Notes")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }
            
            TextField("Describe the fix performed or planned (e.g., replaced ignition coil on cyl #3)", text: $repairFixText)
                .textFieldStyle(.roundedBorder)
            
            if let error = repairNotesError {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.primary)
                }
                .padding(8)
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            Button {
                Task { await generateRepairOrderNotes() }
            } label: {
                HStack(spacing: 8) {
                    if isGeneratingNotes {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "doc.text.fill")
                    }
                    Text(isGeneratingNotes ? "Generating..." : "Generate 3 C's")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background((!repairFixText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isGeneratingNotes) ? category.color : Color.gray)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(repairFixText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGeneratingNotes)
            
            if let notes = repairNotes {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Result (≤500 chars)")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Button {
                            copyNotesToPasteboard()
                        } label: {
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(category.color)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Text(notes)
                        .font(.body)
                        .foregroundColor(.primary)
                        .textSelection(.enabled)
                        .padding()
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    if showCopyConfirmation {
                        Text("Copied")
                            .font(.caption)
                            .foregroundColor(.green)
                            .transition(.opacity)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func generateRepairOrderNotes() async {
        repairNotesError = nil
        isGeneratingNotes = true
        
        var context = aiResponse
        for exchange in followUpExchanges {
            context += "\n\nUser Follow-Up:\n\(exchange.user)\nAssistant Response:\n\(exchange.ai)"
        }
        
        let fix = repairFixText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            let notes = try await ChatGPTService.shared.generateRepairOrderNotes(
                category: category,
                previousAIWithFollowups: context,
                fix: fix
            )
            repairNotes = notes
            repairNotesError = nil
        } catch {
            repairNotesError = error.localizedDescription
        }
        
        isGeneratingNotes = false
    }
    
    private func copyNotesToPasteboard() {
        guard let notes = repairNotes else { return }
        UIPasteboard.general.string = notes
        showCopyConfirmation = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showCopyConfirmation = false
        }
    }

    
    private var shareText: String {
        var text = """
        PocketForeman Assistant - Diagnostic Report
        Category: \(category.rawValue)
        
        \(aiResponse)
        """
        
        if !followUpExchanges.isEmpty {
            text += "\n\nFollow-Ups:\n"
            for (idx, ex) in followUpExchanges.enumerated() {
                text += "\n\(idx + 1). You: \(ex.user)\nAssistant: \(ex.ai)\n"
            }
        }
        
        if let notes = repairNotes {
            text += "\n\nRepair Order Notes:\n\(notes)\n"
        }
        
        return text
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ResultView(
            category: .engine,
            aiResponse: """
            **Likely Causes**
            1. Faulty ignition coil (most likely)
            2. Worn spark plugs
            3. Vacuum leak
            
            **Diagnostic Steps**
            1. Connect OBD-II scanner and read codes
            2. Perform cylinder balance test
            3. Inspect ignition coils for cracks
            
            **Parts & Tools Needed**
            - OBD-II scanner
            - Spark plug socket
            - Replacement ignition coils (if needed)
            
            **Estimated Repair Difficulty**: Medium
            
            **Safety Warnings**
            - Disconnect battery before working on ignition system
            - Allow engine to cool before inspection
            """,
            onNewDiagnosis: {}
        )
    }
}
