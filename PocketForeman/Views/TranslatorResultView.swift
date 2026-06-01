//
//  TranslatorResultView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import SwiftUI

// MARK: - Translator Result View
struct TranslatorResultView: View {
    let originalText: String
    let translation: String
    let onNewTranslation: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showCopyConfirmation = false
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Success Header
                successHeader
                
                // Original Text Card
                originalTextCard
                
                // Translation Card
                translationCard
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Translation Complete")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") {
                    // Call the onNewTranslation closure which should navigate back to home
                    onNewTranslation()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .alert("Copied!", isPresented: $showCopyConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The professional translation has been copied to your clipboard.")
        }
    }
    
    // MARK: - Success Header
    private var successHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "text.bubble.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 4) {
                Text("Translation Ready")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.primary)
                
                Text("Your text has been professionally translated")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Original Text Card
    private var originalTextCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "wrench.fill")
                    .font(.title3)
                    .foregroundColor(.orange)
                
                Text("What You Said")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Divider()
            
            Text(originalText)
                .font(.body)
                .foregroundColor(.primary)
                .padding(12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Translation Card
    private var translationCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.title3)
                    .foregroundColor(.green)
                
                Text("Professional Translation")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button {
                    copyTranslation()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.on.doc")
                        Text("Copy")
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.15))
                    .foregroundColor(.green)
                    .clipShape(Capsule())
                }
            }
            
            Divider()
            
            Text(translation)
                .font(.body)
                .foregroundColor(.primary)
                .textSelection(.enabled)
                .padding(12)
                .background(Color.green.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1)
                )
            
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
    
    // MARK: - Helper Methods
    private func copyTranslation() {
        UIPasteboard.general.string = translation
        showCopyConfirmation = true
    }
    
    private var shareText: String {
        """
        PocketForeman Technician Translator
        
        Original: \(originalText)
        
        Professional Translation: \(translation)
        """
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        TranslatorResultView(
            originalText: "this job is taking forever because the last guy who touched it was an idiot",
            translation: "Previous repair history indicates improper prior workmanship, requiring additional diagnostic time to establish correct baseline.",
            onNewTranslation: {}
        )
    }
}