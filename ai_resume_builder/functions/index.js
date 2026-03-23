const { onCall, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const { GoogleGenAI } = require("@google/genai");

admin.initializeApp();

// Ensure you set the default API key in Firebase Environment Variables
// E.g., via `firebase functions:secrets:set GEMINI_API_KEY`
const DEFAULT_API_KEY = process.env.GEMINI_API_KEY || "AIzaSy_YOUR_HIDDEN_DEFAULT_SERVER_KEY";

exports.generateGeminiContent = onCall({ maxInstances: 15, memory: "256MiB" }, async (request) => {
    // 1. Verify user is authenticated to prevent public abuse of your key
    if (!request.auth) {
        throw new HttpsError('unauthenticated', 'User must be securely logged in to generate resumes.');
    }

    const { prompt, systemInstruction, userKey } = request.data;

    if (!prompt) {
        throw new HttpsError('invalid-argument', 'A prompt is strictly required.');
    }

    try {
        // 2. Securely select the API key. 
        // If the user didn't enter a custom key in the app, use the hidden master key.
        const apiKey = userKey || DEFAULT_API_KEY;
        const ai = new GoogleGenAI({ apiKey });

        const config = {};
        if (systemInstruction) {
            config.systemInstruction = systemInstruction;
        }

        // 3. Execute the AI query from Google's secure servers
        const response = await ai.models.generateContent({
            model: "gemini-2.5",
            contents: prompt,
            config: config
        });

        // 4. Return exclusively the generated string back to the user's phone
        return { text: response.text };
    } catch (error) {
        console.error("Gemini Execution Error:", error);
        throw new HttpsError('internal', 'AI Generation failed continuously. Please try again or check your custom API key.');
    }
});
