# PocketForeman

> An AI-powered automotive diagnostic assistant for professional technicians — built for iOS with SwiftUI.

**Portfolio project by Travis Todd** | [More info & support](https://sites.google.com/view/tech-todd/home)

---

## Overview

PocketForeman puts an expert diagnostic assistant in a technician's pocket. It guides users through category-specific questionnaires, sends the collected data to OpenAI's GPT-4o-mini model (with optional image context), and returns a structured, technician-level diagnostic report. The conversation doesn't stop there — technicians can ask follow-up questions and generate formatted Repair Order notes directly from the result.

---

## Features

### Diagnostic Categories
Eight specialized workflows, each with tailored intake questions:

| Category | Focus |
|---|---|
| Engine Diagnostics | Codes, symptoms, misfires, OBD data |
| Electrical Systems | Battery, wiring, modules, key fobs |
| Brake Systems | Noise, pedal feel, bleeding, hardware |
| Transmission | Shift quality, fluid, slipping, codes |
| Suspension & Steering | Noise, pull, alignment, handling |
| HVAC Systems | A/C pressures, airflow, refrigerant |
| General Maintenance | Service schedules, fluid specs, intervals |
| Technician Translator | Converts raw technician thoughts into professional customer-ready language |

### AI Diagnostic Report
- Adaptive prompt engine — detects how-to/informational questions vs. active fault diagnostics and adjusts response format accordingly
- Optional image upload for visual inspection context (sent as base64 to the vision-capable model)
- Ranked probable causes, numbered diagnostic steps, parts/tools list, and difficulty rating

### Follow-Up Conversations
- Threaded follow-up Q&A on any result screen
- Full conversational context (original response + prior follow-ups) is passed with each follow-up for coherent multi-turn diagnostics

### Repair Order Notes Generator
- Input the fix performed or planned
- Generates the industry-standard "3 C's" format: **Concern / Cause / Correction**
- Output capped at 500 characters for repair order field compatibility
- One-tap copy to clipboard

### Session History
- All diagnostic sessions are persisted locally
- Quick-stats dashboard shows total diagnostics run and today's count
- History view accessible from the home screen

### Share & Export
- Any result (report + follow-ups + RO notes) can be shared as plain text via the native iOS share sheet

---

## Tech Stack

| Layer | Technology |
|---|---|
| Platform | iOS (SwiftUI) |
| Language | Swift |
| Architecture | MVVM |
| AI Backend | OpenAI GPT-4o-mini via REST API |
| Image Support | UIKit `UIImage` → base64 for vision requests |
| Persistence | `UserDefaults` + local JSON encoding |
| Concurrency | Swift async/await |

---

## Project Structure

```
PocketForeman/
├── Models/
│   ├── Models.swift           # Domain types: DiagnosticCategory, DiagnosticSession, API models
│   ├── ChatGPTService.swift   # OpenAI API client + prompt builder
│   └── PersistenceService.swift
├── ViewModels/
│   ├── QuestionnaireViewModel.swift
│   └── HistoryViewModel.swift
└── Views/
    ├── HomeView.swift          # Category grid + stats dashboard
    ├── QuestionnaireView.swift # Dynamic intake form per category
    ├── ResultView.swift        # AI report, follow-up thread, RO notes generator
    ├── TranslatorResultView.swift
    ├── HistoryView.swift
    └── HelpView.swift
```

---

## Notes

- This repository is a **portfolio showcase** and is not intended for public use or distribution.

- AI responses are for reference only and should always be verified by a qualified technician.

---

*For more information, visit [https://sites.google.com/view/tech-todd/home](https://sites.google.com/view/tech-todd/home)*
