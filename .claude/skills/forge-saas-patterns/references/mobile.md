# Native mobile apps (React Native / Expo / Flutter)

- Share business rules with the web through the API, not duplicated logic;
  share types/schemas (TS monorepo package or generated clients from OpenAPI).
- Navigation: platform-native patterns (stack + tabs), deep links / universal
  links for invitation and RSVP URLs, back gesture on Android.
- Layout: safe areas, notches, dynamic type / font scaling, dark mode,
  44pt (iOS) / 48dp (Android) touch targets, keyboard avoidance on forms.
- Network: assume slow and offline — optimistic UI with rollback, request
  retry with backoff, cached reads, clear offline banners, queued writes
  replayed when back online (idempotency keys).
- Auth: secure storage for tokens (Keychain / Keystore via expo-secure-store
  or flutter_secure_storage); biometric unlock optional; never store secrets
  in the bundle.
- Push notifications: explicit permission ask at a meaningful moment, per-type
  preferences, tokens per device per user, server-side send via provider.
- Performance: list virtualization (FlashList / ListView.builder), image
  caching and sizing, avoid re-renders, startup time budget (< 2 s cold on
  mid-range Android).
- Accessibility: labels, roles, focus order, screen reader (VoiceOver,
  TalkBack) checks, contrast.
- Testing: unit + component tests; Maestro flows (free, YAML) or Detox for
  React Native/Expo end-to-end; Flutter `integration_test`. Run on a local
  simulator/emulator; screenshots via `mobile-snap.sh`.
- Release: versioning, OTA updates (Expo Updates / CodePush alternatives)
  only for JS/asset changes, store review guidelines, staged rollouts,
  crash reporting with release tags. The agent never submits to app stores.
