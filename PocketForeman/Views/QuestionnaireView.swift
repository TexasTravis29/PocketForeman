//
//  QuestionnaireView.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import SwiftUI
import PhotosUI
import Combine
import UIKit

// MARK: - Questionnaire View
struct QuestionnaireView: View {
    @StateObject private var viewModel: QuestionnaireViewModel
    @EnvironmentObject var historyViewModel: HistoryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var shouldDismissToRoot = false
    
    init(category: DiagnosticCategory) {
        _viewModel = StateObject(wrappedValue: QuestionnaireViewModel(category: category))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Category Header
                categoryHeader
                
                questionsSection
                
                if let error = viewModel.errorMessage {
                    errorBanner(error)
                }
                
                submitButton
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(viewModel.category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: viewModel.imagePickerItem) { _, _ in
            Task {
                await viewModel.processSelectedImage()
            }
        }
        .navigationDestination(isPresented: $viewModel.showResult) {
            if let response = viewModel.aiResponse {
                if viewModel.category == .translator {
                    TranslatorResultView(
                        originalText: viewModel.responses["trans_input"] ?? "",
                        translation: response,
                        onNewTranslation: {
                            viewModel.resetForm()
                            shouldDismissToRoot = true
                        }
                    )
                } else {
                    ResultView(
                        category: viewModel.category,
                        aiResponse: response,
                        onNewDiagnosis: {
                            viewModel.resetForm()
                            shouldDismissToRoot = true
                        }
                    )
                }
            }
        }
        .onChange(of: shouldDismissToRoot) { _, newValue in
            if newValue {
                // Reset the flag and dismiss to root
                shouldDismissToRoot = false
                dismiss()
            }
        }
    }
    
    // MARK: - Category Header
    private var categoryHeader: some View {
        HStack(spacing: 16) {
            Image(systemName: viewModel.category.icon)
                .font(.system(size: 28))
                .foregroundColor(viewModel.category.color)
                .frame(width: 56, height: 56)
                .background(viewModel.category.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Diagnostic Questionnaire")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Answer the questions below for AI analysis")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Questions Section
    private var questionsSection: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.questions) { question in
                QuestionCard(
                    question: question,
                    answer: binding(for: question.id),
                    selectedImage: $viewModel.selectedImage,
                    imagePickerItem: $viewModel.imagePickerItem,
                    onClearImage: viewModel.clearImage
                )
            }
        }
    }
    
    private func binding(for questionId: String) -> Binding<String> {
        Binding(
            get: { viewModel.responses[questionId] ?? "" },
            set: { viewModel.responses[questionId] = $0 }
        )
    }
    
    // MARK: - Error Banner
    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Submit Button
    private var submitButton: some View {
        Button {
            Task {
                await viewModel.submitQuestionnaire()
                historyViewModel.loadSessions()
            }
        } label: {
            HStack(spacing: 12) {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Image(systemName: "paperplane.fill")
                }
                
                Text(viewModel.isLoading ? 
                     (viewModel.category == .translator ? "Translating..." : "Analyzing...") : 
                     (viewModel.category == .translator ? "Translate to Professional" :
                      viewModel.category == .general ? "AI Service Recommendations" : "Get AI Foreman Input"))
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(viewModel.isFormValid && !viewModel.isLoading ? viewModel.category.color : Color.gray)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!viewModel.isFormValid || viewModel.isLoading)
        .padding(.top, 8)
    }
}

// MARK: - Question Card
struct QuestionCard: View {
    let question: DiagnosticQuestion
    @Binding var answer: String
    @Binding var selectedImage: UIImage?
    @Binding var imagePickerItem: PhotosPickerItem?
    let onClearImage: () -> Void
    
    @State private var showCameraPicker: Bool = false
    @State private var showLibraryPicker: Bool = false
    @State private var showSourceDialog: Bool = false
    @State private var showNoCameraAlert: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Question Label
            HStack {
                Text(question.text)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.primary)
                
                if question.inputType == .image {
                    Text("(Optional)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Input Field
            switch question.inputType {
            case .textField:
                TextField(question.placeholder, text: $answer)
                    .textFieldStyle(CustomTextFieldStyle())
                
            case .textArea:
                TextEditor(text: $answer)
                    .frame(minHeight: 100)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        Group {
                            if answer.isEmpty {
                                Text(question.placeholder)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 16)
                            }
                        },
                        alignment: .topLeading
                    )
                
            case .image:
                imageInputView
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    // MARK: - Image Input View
    private var imageInputView: some View {
        VStack(spacing: 12) {
            if let image = selectedImage {
                // Selected Image Preview
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    Button {
                        onClearImage()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(8)
                }
            } else {
                // Tap to open native camera (with built-in library button). Fallback to Photos if no camera.
                Button {
                    showSourceDialog = true
                } label: {
                    VStack(spacing: 12) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                        
                        Text("Tap to add photo")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .fullScreenCover(isPresented: $showCameraPicker) {
                    NativeCameraPicker(onImagePicked: { image in
                        self.selectedImage = image
                    })
                    .ignoresSafeArea()
                }
                // Fallback Photos picker (used when the device has no camera)
                .photosPicker(isPresented: $showLibraryPicker, selection: $imagePickerItem, matching: .images, preferredItemEncoding: .automatic)
                .confirmationDialog("Add Photo", isPresented: $showSourceDialog, titleVisibility: .visible) {
                    Button("Take Photo") {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showCameraPicker = true
                        } else {
                            showNoCameraAlert = true
                        }
                    }
                    Button("Choose from Library") { showLibraryPicker = true }
                    Button("Cancel", role: .cancel) {}
                }
                .alert("Camera Unavailable", isPresented: $showNoCameraAlert) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("This device doesn't have a camera available.")
                }
            }
        }
    }
}

// MARK: - Custom TextField Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        QuestionnaireView(category: .engine)
    }
    .environmentObject(HistoryViewModel())
}

// MARK: - Native Camera Picker
struct NativeCameraPicker: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    var onImagePicked: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true // enable edit UI similar to your other app
        picker.modalPresentationStyle = .fullScreen
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: NativeCameraPicker
        init(_ parent: NativeCameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let edited = info[.editedImage] as? UIImage {
                parent.onImagePicked(edited)
            } else if let original = info[.originalImage] as? UIImage {
                parent.onImagePicked(original)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
