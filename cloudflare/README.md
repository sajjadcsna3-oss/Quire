# Quire AI Worker

This Worker accepts authenticated document questions, validates Firebase ID tokens, checks an explicit UID allowlist and request limit, then calls the OpenAI Responses API. It returns an answer and page citations limited to pages provided by the app.

## Configure your deployment

1. Create or select a Cloudflare Worker and configure the rate-limit binding used by `wrangler.jsonc`.
2. Add `OPENAI_API_KEY` as an encrypted Worker Secret. Never put it in app code, a public variable, or this repository.
3. Add `FIREBASE_API_KEY` as a Worker variable. It is a Firebase project identifier used for token validation, not an OpenAI credential.
4. Set `ALLOWED_UIDS` to the Firebase user IDs you explicitly authorize. The checked-in config leaves it empty, which denies paid requests until configured.
5. Deploy the Worker and verify the endpoint using a test account and a non-sensitive PDF.

The limit in the example config is five requests per 60 seconds per Cloudflare location; it is not a global spending cap. Firebase anonymous sign-in alone does not grant permission to use the paid endpoint. Add suitable account-level usage controls and abuse protections before wider distribution.

The macOS app endpoint is set in `Quire/Models/CloudAIConfiguration.swift`. If you deploy your own Worker, update that endpoint to your deployment.

## Local checks

From the project root, run:

```sh
node --test cloudflare/worker.test.mjs
```

The tests mock network calls. They do not prove that a live Firebase or OpenAI configuration works. The Worker does not intentionally log document text, credentials, or provider response bodies; `store: false` is sent to OpenAI, subject to the provider account's data-retention settings.
