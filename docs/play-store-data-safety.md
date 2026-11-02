# Play Store: privacy policy URL and Data safety answers

Draft answers for Play Console, matching `assets/legal/privacy_policy_en.md`.
Re-check both whenever the app starts collecting or sending anything new.
Not legal advice: have the policy and terms reviewed before launch.

## Privacy policy URL

Play needs a public web page. Publish `assets/legal/privacy_policy_en.md`
(and the terms) on any free static host, then paste the URL into
Play Console > App content > Privacy policy. The app shows the same text
under Settings > Privacy policy.

## Data safety form

**Does your app collect or share any of the required user data types?** Yes.

**Is all of the user data collected by your app encrypted in transit?** Yes (HTTPS to the parser proxy).

**Do you provide a way for users to request that their data is deleted?**
No server-side data is kept per user (transcripts are not stored), and there
are no accounts. Answer according to Play's current wording; on-device data is
deleted by clearing app data or uninstalling.

| Data type (Play category) | Collected | Shared | Purpose | Optional? | Notes |
|---|---|---|---|---|---|
| App activity > Other user-generated content (entry text) | Yes | Yes, with the AI provider as a service provider | App functionality | Yes: typing and viewing work without voice; text is only sent when the owner adds an entry | Processed ephemerally, not stored by us |
| Personal info > Name (customer names in `known_parties`) | Yes | Yes, with the AI provider as a service provider | App functionality | Yes | Only names the owner typed or spoke |
| Device or other IDs (random install ID) | Yes | No | App functionality, fraud prevention | No | Random, not tied to hardware IDs |
| Financial info > Purchase history (Play purchase token) | Yes (after billing ships) | No | App functionality (verify subscription) | Yes | Only for subscribers |
| Audio | No | No | — | — | Speech recognition is done by the phone's own recognizer; the app does not record or upload audio |

Play treats data sent to a **service provider** acting on your behalf
differently from "sharing". Check Play's current definitions when filling
the form; the AI provider processes text on our behalf.

## Permissions to declare

- `RECORD_AUDIO`: asked at first mic tap, used only for speech recognition.
- `INTERNET`: sending entry text to the parser proxy.
- Billing permission is added by `in_app_purchase`.

## Before submitting

- [ ] Fill `lib/core/config/app_info.dart` (support email, publisher name, governing law).
- [ ] Have the privacy policy and terms reviewed.
- [ ] Host both pages and add the privacy policy URL in Play Console.
- [ ] Re-read this table against the shipped features (billing, export, reminders).
