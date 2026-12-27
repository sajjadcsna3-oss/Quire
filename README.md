# Quire

Quire is a SwiftUI macOS PDF workspace with a document library, PDF reading and annotation, project organization, and local document tools. Cloud AI summaries and page citations use Firebase Authentication and a Cloudflare Worker proxy; the OpenAI credential belongs in a server-side secret and is not part of this repository.

## Open the app

1. Open `Quire.xcodeproj` in Xcode.
2. Add your Firebase project's `GoogleService-Info.plist` to the `Quire` app target. The local file is intentionally ignored by Git.
3. Resolve the project's Swift package dependencies and run the `Quire` scheme on macOS.

## Cloud AI setup

The app calls the Worker endpoint configured in `Quire/Models/CloudAIConfiguration.swift`. To use your own backend, configure Firebase Authentication and deploy `cloudflare/worker.mjs` with the settings described in `cloudflare/README.md`. Store `OPENAI_API_KEY` as an encrypted Cloudflare Worker secret. Keep account IDs and credentials out of source control.

Cloudflare usage and OpenAI API usage can have separate limits or charges. The Worker checks Firebase sign-in, an allowed-user list, request limits, and constrains returned citations to supplied page numbers. Conversion through CloudConvert is not configured in this project.

## Project layout

- `Quire/Models` — document and processing models
- `Quire/ViewModels` — app state and tool workflows
- `Quire/Views` — SwiftUI screens grouped by feature
- `cloudflare` — Cloudflare Worker source and tests
- `functions` — optional Firebase callable-function backend source
- `Tests` — local validation helpers

## Worker checks

Run `node --test cloudflare/worker.test.mjs` with Node.js to run mocked Worker tests. These tests do not call OpenAI or verify a live deployment.
