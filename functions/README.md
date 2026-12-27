# Quire document AI

The macOS app uses Firebase Core, anonymous Authentication and the callable
function `quireAsk` in `us-central1`. Its Firebase project comes from
`Quire/GoogleService-Info.plist`.

The OpenAI key belongs in Secret Manager as `OPENAI_API_KEY`, accessible only
to the function. Never store it in a client-readable Firestore document,
Realtime Database node or the app bundle.

Deployment prerequisites:
- Firebase project `ai-chatbot-ask-ai-bot` with billing enabled for Functions.
- Anonymous sign-in enabled in Firebase Authentication.
- Firestore provisioned for the server-only hourly usage counters.
- Firebase CLI authenticated to the project.
- Node 22 and npm.

From the repository root:
```sh
cd functions
npm install
cd ..
firebase functions:secrets:set OPENAI_API_KEY --project ai-chatbot-ask-ai-bot
firebase deploy --only functions:quire:quireAsk --project ai-chatbot-ask-ai-bot
```

The deployment asks for `QUIRE_OPENAI_MODEL`. The default is `gpt-4.1-mini`;
select a model available to your paid OpenAI API project. Usage is limited
to 30 calls per anonymous account per hour, 200 pages and 180,000 characters.
Anonymous authentication and this quota are a baseline, not a complete
production abuse control. Enable App Check with an appropriate macOS
attestation provider before public distribution.

No PDF text or answers are written to Firestore. OpenAI requests specify
`store: false`. Firestore stores only an account's hourly count and timestamp.
Protect `quireAIUsage` from client reads/writes in your existing Firestore rules.

In the app, Preferences → Intelligence → turn off “Process on this Mac only”.
“Ask before using cloud models” prompts before each document upload.
Ask Quire's summary and date buttons then use the same authenticated endpoint.

Validation performed locally:
- JavaScript syntax checked with Node.
- Live cloud response requires the above backend configuration and deployment.
