//
//  AIDisclaimerModal.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import SwiftUI

struct AIDisclaimerModal: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            // Title
            Text("Important Notice")
                .font(.title2.weight(.bold))
                .foregroundColor(.primary)
            
            // Message
            Text("PocketForeman uses AI to assist with diagnostics. Responses are for reference only and should be verified by a qualified technician. Always follow proper safety procedures.")
                .font(.body)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            
            // Button
            Button {
                markDisclaimerAsShown()
                isPresented = false
            } label: {
                Text("I Understand")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(32)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
        .padding(32)
    }
    
    private func markDisclaimerAsShown() {
        UserDefaults.standard.set(true, forKey: "HasShownAIDisclaimer")
    }
}

// Helper to check if disclaimer has been shown
extension UserDefaults {
    var hasShownAIDisclaimer: Bool {
        return bool(forKey: "HasShownAIDisclaimer")
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.3)
            .ignoresSafeArea()
        
        AIDisclaimerModal(isPresented: .constant(true))
    }
}