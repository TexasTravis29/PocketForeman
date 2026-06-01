//
//  PocketForemanApp.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import SwiftUI
import Combine

@main
struct PocketForemanApp: App {
    @StateObject private var historyViewModel = HistoryViewModel()
    @State private var showDisclaimerModal = false
    
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(historyViewModel)
                .onAppear {
                    checkAndShowDisclaimer()
                }
                .overlay(
                    // Disclaimer Modal Overlay
                    Group {
                        if showDisclaimerModal {
                            ZStack {
                                Color.black.opacity(0.4)
                                    .ignoresSafeArea()
                                
                                DisclaimerModalView(isPresented: $showDisclaimerModal)
                            }
                            .animation(.easeInOut(duration: 0.3), value: showDisclaimerModal)
                        }
                    }
                )
        }
    }
    
    private func checkAndShowDisclaimer() {
        if !UserDefaults.standard.bool(forKey: "HasShownAIDisclaimer") {
            showDisclaimerModal = true
        }
    }
}

// MARK: - Disclaimer Modal (Inline)
struct DisclaimerModalView: View {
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
                UserDefaults.standard.set(true, forKey: "HasShownAIDisclaimer")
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
}
