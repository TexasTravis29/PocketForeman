//
//  DiagnosticCategory.swift
//  PocketForeman
//
//  Created by Travis Todd on 11/21/25.
//


import Foundation
import SwiftUI

// MARK: - Diagnostic Category
enum DiagnosticCategory: String, CaseIterable, Identifiable, Codable {
    case engine = "Engine Diagnostics"
    case electrical = "Electrical Systems"
    case brakes = "Brake Systems"
    case transmission = "Transmission"
    case suspension = "Suspension & Steering"
    case hvac = "HVAC Systems"
    case general = "General Maintenance"
    case translator = "Technician Translator"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .engine: return "engine.combustion"
        case .electrical: return "bolt.car"
        case .brakes: return "circle.circle"
        case .transmission: return "gearshape.2"
        case .suspension: return "car.side"
        case .hvac: return "thermometer.snowflake"
        case .general: return "wrench.and.screwdriver"
        case .translator: return "text.bubble.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .engine: return .red
        case .electrical: return .yellow
        case .brakes: return .orange
        case .transmission: return .purple
        case .suspension: return .blue
        case .hvac: return .cyan
        case .general: return .gray
        case .translator: return .green
        }
    }
    
    var questions: [DiagnosticQuestion] {
        switch self {
        case .engine:
            return [
                DiagnosticQuestion(id: "eng_1", text: "Describe the engine symptoms or your question", placeholder: "e.g., rough idle, misfiring, stalling, or 'how to enable cylinder deactivation'...", inputType: .textArea),
                DiagnosticQuestion(id: "eng_2", text: "Any check engine light codes?", placeholder: "e.g., P0300, P0171...", inputType: .textField),
                DiagnosticQuestion(id: "eng_3", text: "Vehicle make, model, and year?", placeholder: "e.g., 2019 Toyota Camry", inputType: .textField),
                DiagnosticQuestion(id: "eng_4", text: "Current mileage?", placeholder: "e.g., 85,000", inputType: .textField),
                DiagnosticQuestion(id: "eng_5", text: "When did the issue start?", placeholder: "e.g., 2 weeks ago, after oil change...", inputType: .textField),
                DiagnosticQuestion(id: "eng_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "eng_6", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .electrical:
            return [
                DiagnosticQuestion(id: "elec_1", text: "Describe the electrical issue or your question", placeholder: "e.g., battery drain, lights flickering, or 'how to program key fob'...", inputType: .textArea),
                DiagnosticQuestion(id: "elec_2", text: "Battery age and condition?", placeholder: "e.g., 3 years old, tested at 12.4V", inputType: .textField),
                DiagnosticQuestion(id: "elec_3", text: "Vehicle make, model, and year?", placeholder: "e.g., 2018 Honda Accord", inputType: .textField),
                DiagnosticQuestion(id: "elec_4", text: "Any recent electrical work or modifications?", placeholder: "e.g., aftermarket stereo installed", inputType: .textField),
                DiagnosticQuestion(id: "elec_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "elec_5", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .brakes:
            return [
                DiagnosticQuestion(id: "brk_1", text: "Describe the brake issue or your question", placeholder: "e.g., squealing, pulsating pedal, or 'how to bleed brake system'...", inputType: .textArea),
                DiagnosticQuestion(id: "brk_2", text: "Vehicle make, model, and year?", placeholder: "e.g., 2020 Ford F-150", inputType: .textField),
                DiagnosticQuestion(id: "brk_3", text: "When were brakes last serviced?", placeholder: "e.g., 20,000 miles ago", inputType: .textField),
                DiagnosticQuestion(id: "brk_4", text: "Front, rear, or both affected?", placeholder: "e.g., front only", inputType: .textField),
                DiagnosticQuestion(id: "brk_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "brk_5", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .transmission:
            return [
                DiagnosticQuestion(id: "trans_1", text: "Describe the transmission issue or your question", placeholder: "e.g., slipping, hard shifts, or 'how to check fluid level'...", inputType: .textArea),
                DiagnosticQuestion(id: "trans_2", text: "Automatic or manual?", placeholder: "e.g., 6-speed automatic", inputType: .textField),
                DiagnosticQuestion(id: "trans_3", text: "Vehicle make, model, and year?", placeholder: "e.g., 2017 Chevrolet Silverado", inputType: .textField),
                DiagnosticQuestion(id: "trans_4", text: "Transmission fluid condition?", placeholder: "e.g., dark, burnt smell, low level", inputType: .textField),
                DiagnosticQuestion(id: "trans_5", text: "Any codes present?", placeholder: "e.g., P0700, P0730", inputType: .textField),
                DiagnosticQuestion(id: "trans_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "trans_6", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .suspension:
            return [
                DiagnosticQuestion(id: "susp_1", text: "Describe the suspension/steering issue or your question", placeholder: "e.g., clunking noise, pulling, or 'how to enable air suspension jack mode'...", inputType: .textArea),
                DiagnosticQuestion(id: "susp_2", text: "Vehicle make, model, and year?", placeholder: "e.g., 2016 BMW 3 Series", inputType: .textField),
                DiagnosticQuestion(id: "susp_3", text: "When does the issue occur?", placeholder: "e.g., over bumps, while turning, at highway speeds...", inputType: .textField),
                DiagnosticQuestion(id: "susp_4", text: "Any recent alignment or suspension work?", placeholder: "e.g., new struts 10k miles ago", inputType: .textField),
                DiagnosticQuestion(id: "susp_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "susp_5", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .hvac:
            return [
                DiagnosticQuestion(id: "hvac_1", text: "Describe the HVAC issue or your question", placeholder: "e.g., no cold air, weak airflow, or 'how to recalibrate climate control'...", inputType: .textArea),
                DiagnosticQuestion(id: "hvac_2", text: "Vehicle make, model, and year?", placeholder: "e.g., 2019 Nissan Altima", inputType: .textField),
                DiagnosticQuestion(id: "hvac_3", text: "Which settings are affected?", placeholder: "e.g., AC only, heat only, all modes...", inputType: .textField),
                DiagnosticQuestion(id: "hvac_4", text: "When was refrigerant last checked/filled?", placeholder: "e.g., never, 1 year ago", inputType: .textField),
                DiagnosticQuestion(id: "hvac_pressures", text: "AC system pressures (static, low-side dynamic, high-side dynamic)", placeholder: "e.g., Static: 90 psi, Low: 35 psi, High: 180 psi", inputType: .textField),
                DiagnosticQuestion(id: "hvac_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "hvac_5", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .general:
            return [
                DiagnosticQuestion(id: "gen_1", text: "Describe your question or the issue", placeholder: "e.g., diagnostic issue, how-to question, or general automotive inquiry...", inputType: .textArea),
                DiagnosticQuestion(id: "gen_2", text: "Vehicle make, model, and year?", placeholder: "e.g., 2021 Hyundai Sonata", inputType: .textField),
                DiagnosticQuestion(id: "gen_3", text: "Current mileage?", placeholder: "e.g., 45,000", inputType: .textField),
                DiagnosticQuestion(id: "gen_4", text: "Any warning lights on?", placeholder: "List any dashboard warnings", inputType: .textField),
                DiagnosticQuestion(id: "gen_extra", text: "Additional helpful details", placeholder: "Anything else that might help the diagnosis", inputType: .textArea),
                DiagnosticQuestion(id: "gen_5", text: "Upload relevant image (optional)", placeholder: "", inputType: .image)
            ]
        case .translator:
            return [
                DiagnosticQuestion(id: "trans_input", text: "What do you want to say professionally?", placeholder: "e.g., this job is taking forever because the last guy who touched it was an idiot", inputType: .textArea)
            ]
        }
    }
}

// MARK: - Diagnostic Question
struct DiagnosticQuestion: Identifiable, Codable {
    let id: String
    let text: String
    let placeholder: String
    let inputType: InputType
    
    enum InputType: String, Codable {
        case textField
        case textArea
        case image
    }
}

// MARK: - Questionnaire Response
struct QuestionnaireResponse: Identifiable, Codable {
    let id: UUID
    let questionId: String
    var answer: String
    var imageData: Data?
    
    init(questionId: String, answer: String = "", imageData: Data? = nil) {
        self.id = UUID()
        self.questionId = questionId
        self.answer = answer
        self.imageData = imageData
    }
}

// MARK: - Diagnostic Session
struct DiagnosticSession: Identifiable, Codable {
    let id: UUID
    let category: DiagnosticCategory
    let responses: [QuestionnaireResponse]
    let aiResponse: String
    let timestamp: Date
    var vehicleInfo: String
    
    init(category: DiagnosticCategory, responses: [QuestionnaireResponse], aiResponse: String, vehicleInfo: String = "") {
        self.id = UUID()
        self.category = category
        self.responses = responses
        self.aiResponse = aiResponse
        self.timestamp = Date()
        self.vehicleInfo = vehicleInfo
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

// MARK: - ChatGPT Request/Response Models
struct ChatGPTRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let maxTokens: Int
    
    enum CodingKeys: String, CodingKey {
        case model, messages
        case maxTokens = "max_tokens"
    }
}

struct ChatMessage: Codable {
    let role: String
    let content: [MessageContent]
}

struct MessageContent: Codable {
    let type: String
    let text: String?
    let imageUrl: ImageURL?
    
    enum CodingKeys: String, CodingKey {
        case type, text
        case imageUrl = "image_url"
    }
}

struct ImageURL: Codable {
    let url: String
}

struct ChatGPTResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: ResponseMessage
    }
    
    struct ResponseMessage: Codable {
        let content: String
    }
}

