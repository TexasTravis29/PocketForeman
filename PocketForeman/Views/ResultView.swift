import SwiftUI

// MARK: - Result View
struct ResultView: View {
    let category: DiagnosticCategory
    let aiResponse: String
    let onNewDiagnosis: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Success Header
                successHeader
                
                // AI Response
                responseCard
                
                // Action Buttons
                actionButtons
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
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    shareResult()
                } label: {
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
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var formattedResponse: AttributedString {
        var attributed = AttributedString(aiResponse)
        
        // Basic markdown-like formatting
        // Bold text between ** **
        // This is a simplified version - for full markdown support, 
        // consider using a markdown parsing library
        
        return attributed
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                onNewDiagnosis()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                    Text("New Diagnosis")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(category.color)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            Button {
                dismiss()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "house.fill")
                    Text("Back to Home")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color(.systemGray5))
                .foregroundColor(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
    
    // MARK: - Share Function
    private func shareResult() {
        let shareText = """
        AutoTech Assistant - Diagnostic Report
        Category: \(category.rawValue)
        
        \(aiResponse)
        """
        
        let activityVC = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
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