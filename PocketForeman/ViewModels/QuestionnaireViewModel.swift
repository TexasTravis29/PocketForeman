//
//  QuestionnaireViewModel.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//

import Foundation
import SwiftUI
import PhotosUI
import Combine

// MARK: - Questionnaire ViewModel
@MainActor
class QuestionnaireViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var category: DiagnosticCategory
    @Published var responses: [String: String] = [:]
    @Published var selectedImage: UIImage?
    @Published var imagePickerItem: PhotosPickerItem?
    
    @Published var isLoading = false
    @Published var aiResponse: String?
    @Published var errorMessage: String?
    @Published var showResult = false
    
    // MARK: - Computed Properties
    var questions: [DiagnosticQuestion] {
        category.questions
    }
    
    var isFormValid: Bool {
        // Check if at least the first question (main issue) has an answer
        guard let firstQuestion = questions.first else { return false }
        return !(responses[firstQuestion.id]?.isEmpty ?? true)
    }
    
    // MARK: - Initialization
    init(category: DiagnosticCategory) {
        self.category = category
        // Initialize responses dictionary
        for (index, question) in category.questions.enumerated() {
            if category == .general && index == 0 && question.id == "gen_1" {
                responses[question.id] = "What are the recommended maintenance intervals for this vehicle and mileage"
            } else if category == .translator {
                responses[question.id] = ""
            } else {
                responses[question.id] = ""
            }
        }
    }
    
    // MARK: - Image Processing
    func processSelectedImage() async {
        guard let item = imagePickerItem else { return }
        
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                selectedImage = image
            }
        } catch {
            errorMessage = "Failed to load image: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Submit Questionnaire
    func submitQuestionnaire() async {
        isLoading = true
        errorMessage = nil
        
        // Build responses array
        let questionnaireResponses = questions.compactMap { question -> QuestionnaireResponse? in
            if question.inputType == .image {
                if let image = selectedImage, let imageData = image.jpegData(compressionQuality: 0.8) {
                    return QuestionnaireResponse(questionId: question.id, imageData: imageData)
                }
                return nil
            } else {
                let answer = responses[question.id] ?? ""
                return answer.isEmpty ? nil : QuestionnaireResponse(questionId: question.id, answer: answer)
            }
        }
        
        do {
            let response: String
            
            if let image = selectedImage {
                response = try await ChatGPTService.shared.sendDiagnosticRequestWithImage(
                    category: category,
                    responses: questionnaireResponses,
                    questions: questions,
                    image: image
                )
            } else {
                response = try await ChatGPTService.shared.sendDiagnosticRequest(
                    category: category,
                    responses: questionnaireResponses,
                    questions: questions
                )
            }
            
            aiResponse = response
            showResult = true
            
            // Save to history
            let vehicleInfo = extractVehicleInfo()
            let session = DiagnosticSession(
                category: category,
                responses: questionnaireResponses,
                aiResponse: response,
                vehicleInfo: vehicleInfo
            )
            PersistenceService.shared.addSession(session)
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Helper Methods
    private func extractVehicleInfo() -> String {
        // For translator, we don't need vehicle info
        if category == .translator {
            return "Translation Service"
        }
        
        // Try to find vehicle info from responses (usually question 2 or 3)
        for question in questions {
            if question.text.lowercased().contains("vehicle") || question.text.lowercased().contains("make") {
                if let answer = responses[question.id], !answer.isEmpty {
                    return answer
                }
            }
        }
        return "Vehicle not specified"
    }
    
    func clearImage() {
        selectedImage = nil
        imagePickerItem = nil
    }
    
    func resetForm() {
        for (index, question) in questions.enumerated() {
            if category == .general && index == 0 && question.id == "gen_1" {
                responses[question.id] = "What are the recommended maintenance intervals for this vehicle and mileage"
            } else if category == .translator {
                responses[question.id] = ""
            } else {
                responses[question.id] = ""
            }
        }
        selectedImage = nil
        imagePickerItem = nil
        aiResponse = nil
        errorMessage = nil
        showResult = false
    }
}
