//
//  APIConfig.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import Foundation
import UIKit

// MARK: - API Configuration
struct APIConfig {
    // TODO: Replace with your actual OpenAI API key
    // Consider using environment variables or secure storage in production
    static let openAIAPIKey = "YOUR_OPENAI_API_KEY"
    static let openAIBaseURL = "https://api.openai.com/v1/chat/completions"
    static let model = "gpt-4o" // or "gpt-4-turbo" for vision capabilities
}

// MARK: - ChatGPT Service
class ChatGPTService {
    static let shared = ChatGPTService()
    
    private init() {}
    
    // MARK: - Build Prompt for Category
    func buildPrompt(for category: DiagnosticCategory, responses: [QuestionnaireResponse], questions: [DiagnosticQuestion]) -> String {
        var prompt = """
        You are an expert automotive technician assistant. Analyze the following diagnostic information and provide:
        
        1. **Likely Causes** - List the most probable causes ranked by likelihood
        2. **Diagnostic Steps** - Step-by-step troubleshooting procedure
        3. **Parts & Tools Needed** - Specific parts and tools that may be required
        4. **Estimated Repair Difficulty** - Easy/Medium/Hard with explanation
        5. **Safety Warnings** - Any safety precautions to consider
        6. **Additional Recommendations** - Any other relevant advice
        
        Category: \(category.rawValue)
        
        Customer/Technician Input:
        """
        
        for response in responses {
            if let question = questions.first(where: { $0.id == response.questionId }) {
                if question.inputType != .image && !response.answer.isEmpty {
                    prompt += "\n- \(question.text): \(response.answer)"
                }
            }
        }
        
        prompt += "\n\nProvide a detailed, professional response that a certified technician would find useful."
        
        return prompt
    }
    
    // MARK: - Send Request (Text Only)
    func sendDiagnosticRequest(
        category: DiagnosticCategory,
        responses: [QuestionnaireResponse],
        questions: [DiagnosticQuestion]
    ) async throws -> String {
        let prompt = buildPrompt(for: category, responses: responses, questions: questions)
        
        let messages: [ChatMessage] = [
            ChatMessage(
                role: "system",
                content: [MessageContent(type: "text", text: "You are an expert automotive diagnostic assistant helping professional technicians diagnose and repair vehicles.", imageUrl: nil)]
            ),
            ChatMessage(
                role: "user",
                content: [MessageContent(type: "text", text: prompt, imageUrl: nil)]
            )
        ]
        
        return try await sendRequest(messages: messages)
    }
    
    // MARK: - Send Request (With Image)
    func sendDiagnosticRequestWithImage(
        category: DiagnosticCategory,
        responses: [QuestionnaireResponse],
        questions: [DiagnosticQuestion],
        image: UIImage
    ) async throws -> String {
        let prompt = buildPrompt(for: category, responses: responses, questions: questions)
        
        // Convert image to base64
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw APIError.imageEncodingFailed
        }
        let base64Image = imageData.base64EncodedString()
        let imageURL = "data:image/jpeg;base64,\(base64Image)"
        
        let messages: [ChatMessage] = [
            ChatMessage(
                role: "system",
                content: [MessageContent(type: "text", text: "You are an expert automotive diagnostic assistant helping professional technicians diagnose and repair vehicles. Analyze any images provided for visual diagnosis.", imageUrl: nil)]
            ),
            ChatMessage(
                role: "user",
                content: [
                    MessageContent(type: "text", text: prompt + "\n\nI've also attached an image for visual inspection. Please analyze it and incorporate your findings.", imageUrl: nil),
                    MessageContent(type: "image_url", text: nil, imageUrl: ImageURL(url: imageURL))
                ]
            )
        ]
        
        return try await sendRequest(messages: messages)
    }
    
    // MARK: - Core Request Method
    private func sendRequest(messages: [ChatMessage]) async throws -> String {
        guard let url = URL(string: APIConfig.openAIBaseURL) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(APIConfig.openAIAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = ChatGPTRequest(
            model: APIConfig.model,
            messages: messages,
            maxTokens: 2000
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            // Try to parse error message
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = errorJson["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw APIError.apiError(message)
            }
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let chatResponse = try JSONDecoder().decode(ChatGPTResponse.self, from: data)
        
        guard let content = chatResponse.choices.first?.message.content else {
            throw APIError.emptyResponse
        }
        
        return content
    }
}

// MARK: - API Errors
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case apiError(String)
    case emptyResponse
    case imageEncodingFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP Error: \(code)"
        case .apiError(let message):
            return "API Error: \(message)"
        case .emptyResponse:
            return "Empty response received"
        case .imageEncodingFailed:
            return "Failed to encode image"
        }
    }
}