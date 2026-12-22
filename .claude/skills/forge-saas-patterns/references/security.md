# Security checklist for SaaS code

- **Broken access control** (#1 risk): IDOR checks on every id; tenant scoping; server-side authz; 404 for foreign ids.
- **Injection**: parameterized queries only; no string-built SQL/shell/LDAP; ORM raw queries reviewed.
- **XSS**: framework escaping; no `dangerouslySetInnerHTML`/`v-html` without sanitizer (DOMPurify); strict CSP.
- **CSRF**: SameSite cookies + CSRF token for cookie-auth mutations.
- **SSRF**: user-supplied URLs (webhooks, imports, avatars) go through an allow-list/deny private IP ranges incl. metadata `169.254.169.254`, re-check after DNS resolution and redirects.
- **File uploads**: size/type limits by content sniffing, random names, private bucket, signed URLs, malware scan for user-shared files, no SVG inline rendering.
- **Secrets**: env/secret manager only; never logged; rotate; `.env` in `.gitignore`; `.env.example` with names only.
- **Crypto**: TLS everywhere; argon2id for passwords; AES-GCM via vetted libs; constant-time comparison for tokens/HMAC.
- **Rate limiting**: per IP + per user + per tenant on auth, invites, exports, expensive endpoints.
- **Mass assignment / over-posting**: explicit DTOs; never accept `role`, `tenantId`, `isAdmin` from clients.
- **Sensitive data exposure**: response DTOs; no stack traces in prod; PII minimization and encryption at rest for sensitive fields.
- **Dependency risk**: lockfiles; audit (`npm audit`, `pip-audit`, `osv-scanner`); avoid unmaintained packages.
- **Headers**: HSTS, CSP, X-Content-Type-Options, Referrer-Policy, frame-ancestors.
- **Logging & monitoring**: auth failures, permission denials, admin actions audited.
- **Business logic abuse**: invite spam, trial abuse, coupon stacking, negative quantities, race conditions on limits (use DB constraints/atomic counters).
