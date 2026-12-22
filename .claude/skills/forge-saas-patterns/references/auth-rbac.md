# Authentication & authorization

## Authentication
- Prefer the auth already in the repo or a proven provider (Auth.js, Clerk,
  Auth0, WorkOS, Supabase Auth, Keycloak, Cognito). Never roll your own crypto.
- Sessions: httpOnly, Secure, SameSite=Lax cookies; rotate on login/privilege change.
- Tokens: short-lived access (≤15 min) + rotating refresh with reuse detection.
- Passwords (if owned): argon2id; breached-password check; rate-limit + lockout.
- MFA (TOTP/WebAuthn) for admins; enterprise SSO via SAML/OIDC + SCIM provisioning.
- API keys: show once, store a hash (sha256 + prefix for lookup), scopes,
  expiry, last-used timestamp, per-key rate limits.

## Authorization
- Model: users ↔ memberships (user, tenant, role) ↔ tenants. A user can belong to many tenants.
- Start with RBAC (owner, admin, member, viewer, billing). Add ABAC rules
  (resource owner, team, plan entitlement) through one policy function:
  ```ts
  can(actor, action, resource): boolean   // pure, unit-tested exhaustively
  ```
  Libraries: CASL, Casbin, Oso, Cerbos, OpenFGA/SpiceDB (relationship-based).
- Enforce in the service layer (not only in UI/route guards).
- Express the matrix in a table in the design doc and generate tests from it.
- Plan entitlements (feature limits) are separate from roles: `hasEntitlement(tenant, feature)`.
- Last-owner protection: a tenant must always have ≥1 owner.
- Impersonation/support access: explicit, time-boxed, audited, visible to tenant.

## Good candidate for Rattle verified core
`can()` and entitlement evaluation are small, pure and high-stakes — prove
properties such as "viewer can never mutate", "no role in tenant A grants
access in tenant B", "removing a role never adds permissions".
