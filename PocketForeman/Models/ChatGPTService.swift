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
    static let openAIAPIKey: String = {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String else {
            fatalError("OPENAI_API_KEY not found in Info.plist for the running target. Add it under the app target's Info > Custom iOS Target Properties.")
        }
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            fatalError("OPENAI_API_KEY is empty in Info.plist. Provide a valid API key string.")
        }
        return key
    }()
    
    static let openAIBaseURL = "https://api.openai.com/v1/chat/completions"
    // Use a vision-capable model to support array-based content and images
    static let model = "gpt-4o-mini"
}

// MARK: - ChatGPT Service
class ChatGPTService {
    static let shared = ChatGPTService()
    
    private init() {}
    
    // MARK: - Build Prompt for Category
    func buildPrompt(for category: DiagnosticCategory, responses: [QuestionnaireResponse], questions: [DiagnosticQuestion]) -> String {
        
        // Special handling for Technician Translator
        if category == .translator {
            guard let response = responses.first,
                  let _ = questions.first(where: { $0.id == response.questionId }),
                  !response.answer.isEmpty else {
                return "Please provide text to translate."
            }
            
            return """
            You are a professional communication translator for automotive technicians. Your job is to translate raw technician thoughts into polished, professional language suitable for customer communication, repair orders, or management discussions.

            Technician's raw thought: "\(response.answer)"

            Translate this into professional language that:
            - Maintains the technical accuracy
            - Uses appropriate professional tone
            - Removes any unprofessional language
            - Is suitable for customer or management communication
            - Keeps the core message intact

            Provide only the professional translation, no extra commentary.
            """
        }
        
        // Special handling for General Maintenance
        if category == .general {
            var maintenancePrompt = """
            You are an expert automotive maintenance advisor for professional technicians. Provide maintenance guidance with:
            - Maintenance schedule items due now or upcoming (by mileage/time)
            - Service intervals and specifications
            - Priority levels (Due Now, Due Soon, Future)
            - Why each service is important (brief technical reasoning)
            - Parts/fluids specifications when relevant

            Use professional technician language. Focus on factory maintenance schedules and best practices.

            """
            
            // Add vehicle and mileage info
            for response in responses {
                if let question = questions.first(where: { $0.id == response.questionId }) {
                    if question.inputType != .image && !response.answer.isEmpty {
                        maintenancePrompt += "\n- \(question.text): \(response.answer)"
                    }
                }
            }
            
            maintenancePrompt += "\n\nProvide maintenance recommendations and explain the importance of specific services when asked."
            
            return maintenancePrompt
        }
        
        // Original diagnostic prompt for other categories - but make it adaptive
        
        // Detect if this is a "how-to" or informational question vs diagnostic
        let allResponses = responses.compactMap { response in
            if let question = questions.first(where: { $0.id == response.questionId }),
               question.inputType != .image && !response.answer.isEmpty {
                return response.answer.lowercased()
            }
            return nil
        }.joined(separator: " ")
        
        let isHowToQuestion = allResponses.containsAnyOf(["how to", "how do", "how can", "enable", "activate", "turn on", "procedure", "steps to", "how does", "explain how", "jack mode", "service mode", "calibrate", "reset", "program", "setup", "configure"])
        let isInformationalQuestion = allResponses.containsAnyOf(["what is", "what does", "explain", "tell me about", "difference between", "why does", "when should", "where is"])
        
        var prompt: String
        
        if isHowToQuestion || isInformationalQuestion {
            prompt = """
            You are an expert automotive technician providing guidance. Based on the request below, provide:
            - Clear step-by-step procedure (numbered)
            - Required tools/equipment (if applicable)
            - Important precautions, warnings, or safety notes
            - Vehicle-specific details when relevant
            - Professional tips, torque specs, or best practices
            - Any special considerations for the specific make/model

            Focus on practical, actionable guidance. Use professional technician language.

            Category: \(category.rawValue)

            Request:
            """
        } else {
            prompt = """
            You are an expert automotive technician assistant. Analyze the diagnostic info below and respond with:
            - Top 2-3 likely causes (ranked)
            - Key diagnostic steps (numbered, concise)
            - Parts/tools needed (brief list)
            - Difficulty: Easy/Medium/Hard (one line)
            - Safety warnings if critical

            Be concise. Skip filler. Technician-level language only.

            Category: \(category.rawValue)

            Input:
            """
        }
        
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
                content: [MessageContent(type: "text", text: "You are an expert automotive diagnostic assistant for professional technicians. Always provide a precise, step-by-step diagnostic path with specific tools, measurements, and clear pass/fail criteria. Use concise, technical language. If information is missing, list the exact follow-up questions needed to proceed. Prefer actionable procedures over general advice.", imageUrl: nil)]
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
                content: [MessageContent(type: "text", text: "You are an expert automotive diagnostic assistant for professional technicians. Always provide a precise, step-by-step diagnostic path with specific tools, measurements, and clear pass/fail criteria. Use concise, technical language. If information is missing, list the exact follow-up questions needed to proceed. Prefer actionable procedures over general advice. Analyze any images provided for visual diagnosis and incorporate concrete observations into the procedure.", imageUrl: nil)]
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
    
    // MARK: - Send Follow-Up (Text Only)
    func sendFollowUp(
        category: DiagnosticCategory,
        previousAI: String,
        followUp: String
    ) async throws -> String {
        let followUpPrompt = """
        You are continuing an automotive diagnostic consultation. Use the previous AI diagnostic response as context and answer the user's follow-up precisely and procedurally.

        Category: \(category.rawValue)

        Previous AI Diagnostic Response:
        \(previousAI)

        User Follow-Up:
        \(followUp)

        Return a concise, measurement-driven update to the diagnostic path. If needed, include additional steps with tools, expected values/ranges, and clear pass/fail branches.
        """

        let messages: [ChatMessage] = [
            ChatMessage(
                role: "system",
                content: [MessageContent(type: "text", text: "You are an expert automotive diagnostic assistant for professional technicians. Always provide a precise, step-by-step diagnostic path with specific tools, measurements, and clear pass/fail criteria. Use concise, technical language. If information is missing, list the exact follow-up questions needed to proceed. Prefer actionable procedures over general advice.", imageUrl: nil)]
            ),
            ChatMessage(
                role: "user",
                content: [MessageContent(type: "text", text: followUpPrompt, imageUrl: nil)]
            )
        ]

        return try await sendRequest(messages: messages)
    }
    
    // MARK: - Generate Repair Order Notes (3 C's)
    func generateRepairOrderNotes(
        category: DiagnosticCategory,
        previousAIWithFollowups: String,
        fix: String
    ) async throws -> String {
        let prompt = """
        You are preparing concise repair order notes for a professional automotive service ticket. Using the previous diagnostic context and the provided correction/fix, produce three sections labeled exactly as:
        Concern: <one-sentence summary of customer's or technician's concern>
        Cause: <one-sentence root cause>
        Correction: <one-sentence correction performed or recommended>

        Constraints:
        - Total length across all three lines must be 500 characters or less.
        - Use concise, professional service language.
        - Do not include extra commentary or headings beyond the three lines.

        Category: \(category.rawValue)

        Previous Diagnostic Context:
        \(previousAIWithFollowups)

        Correction/Fix:
        \(fix)
        """

        let messages: [ChatMessage] = [
            ChatMessage(
                role: "system",
                content: [MessageContent(type: "text", text: "You are an expert automotive service writer. Output must be concise and formatted for repair orders.", imageUrl: nil)]
            ),
            ChatMessage(
                role: "user",
                content: [MessageContent(type: "text", text: prompt, imageUrl: nil)]
            )
        ]

        let result = try await sendRequest(messages: messages)

        // Ensure the response is within 500 characters (truncate softly if needed)
        if result.count > 500 {
            let index = result.index(result.startIndex, offsetBy: 500)
            return String(result[..<index])
        }
        return result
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
        
        #if DEBUG
        let masked = APIConfig.openAIAPIKey.prefix(6) + "***"
        print("[ChatGPTService] Using OpenAI key: \(masked)")
        #endif
        
        let requestBody = ChatGPTRequest(
            model: APIConfig.model,
            messages: messages,
            maxTokens: 1000
        )
        
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(requestBody)
        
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

// MARK: - String Extension for Contains Any
extension String {
    func containsAnyOf(_ phrases: [String]) -> Bool {
        for phrase in phrases {
            if self.contains(phrase) {
                return true
            }
        }
        return false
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

