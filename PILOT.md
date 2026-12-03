# WORKLINK — Ibiza pilot

This branch extends the existing client with 18 sectors, six common module filters, location text and expiry dates. It retains authentication, chat and social interactions. It is not a production release.

## Deployment
For a fresh database apply schema.sql, then migration_v1.sql; for an existing database inspect the actual schema and apply the additive migration only if compatible. Test two distinct authenticated accounts. Do not publish until moderation/reporting, privacy, upload security, translations, SOS notifications and food-safety fields are implemented. Location filtering is text-based, not GPS. Matching is not implemented. No real-device installation or backend migration has been verified by this commit. Android CI produces a debug-signed test APK.

## Acceptance checks
Register two users; publish and filter a post in each of six sections; check chat, private bookmarks, likes and comments; verify another account cannot delete your posts or read your private messages; verify expired posts are excluded for other users; install Android build on supported devices. Validate expiry/timezone, consent and location display.