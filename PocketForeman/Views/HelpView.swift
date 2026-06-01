//
//  HelpView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/26/25.
//


//

import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Support & Information") {
                    Link(destination: URL(string: "https://sites.google.com/view/tech-todd/privacy-policy")!) {
                        HStack {
                            Image(systemName: "hand.raised")
                                .foregroundColor(.blue)
                            VStack(alignment: .leading) {
                                Text("Privacy Policy")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text("Learn how your data is protected")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    Link(destination: URL(string: "https://sites.google.com/view/tech-todd/terms-of-service")!) {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.green)
                            VStack(alignment: .leading) {
                                Text("Terms of Service")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text("App usage terms and conditions")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    Link(destination: URL(string: "https://sites.google.com/view/tech-todd/support")!) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(.orange)
                            VStack(alignment: .leading) {
                                Text("Support")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text("Get help and contact support")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                }
                
                Section("App Information") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    VStack(spacing: 8) {
                        Image("TechToddLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 160)
                            .padding(.top, 8)
                        Text("Apps for Technicians")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Help & Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    HelpView()
}
