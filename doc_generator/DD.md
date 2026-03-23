# System Design Document (DD)

**AI Resume & CV Builder Pro**

---

## 1. System Architecture

The system follows a standard client-side architecture using Flutter for cross-platform compatibility. State management is handled by Provider, ensuring reactive UI updates. Storage relies on SharedPreferences for an offline-first experience, with JSON serialization for complex object storage.

## 2. High-Level Components

| Component | Responsibility | Technique |
|---|---|---|
| Frontend UI | Rendering responsive user interfaces | Flutter widgets & Material Design |
| State Management | Decoupling business logic from UI | Provider (ChangeNotifier) |
| Local Storage | Persisting user data offline | SharedPreferences JSON strings |
| AI Service | Handling Generative AI interactions | Google Generative AI SDK (Gemini) |
| PDF Engine | Generating high-fidelity resumes | pdf & printing packages |

## 3. Data Models

- ResumeData: Central model tracking title, DocumentType (Resume/CV), PersonalInfo, Education, Skills, WorkExperience, ResearchPublications, and References.
- VersionSnapshot: Tracks iterations of ResumeData over time.
- ResumeCategory: Tracks industry groupings for UI analytics.

## 4. AI Integration Strategy

All AI prompts are engineered to return specific structured responses (e.g., Markdown or JSON). The AI service encapsulates the API keys and handles fallback mechanisms when keys are unavailable or API limits are hit.

