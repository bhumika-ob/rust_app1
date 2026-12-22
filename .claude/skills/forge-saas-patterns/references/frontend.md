# Frontend

- Follow the repo's framework (Next.js/Remix/React/Vue/Svelte/Angular) and component library. Don't introduce a second state or styling system.
- Server state via a query cache (TanStack Query, SWR, RSC + server actions); client state minimal and local. URL holds filters/pagination.
- Forms: schema-shared validation (zod + react-hook-form or equivalent); server errors mapped to fields; disable double-submit; optimistic updates with rollback.
- Every data view has loading (skeleton), empty (with CTA), error (retry), and no-permission states.
- Permissions in UI only hide/disable — server still enforces. Read capabilities from a `/me` or session payload.
- Tenant switcher resets caches; tenant in URL or subdomain for shareable links.
- Accessibility: semantic HTML, labelled inputs, keyboard paths, visible focus, `aria-live` for async results, WCAG 2.2 AA contrast; test with axe in e2e.
- Performance: code-split routes, image optimization, virtualize long lists, avoid waterfalls, Core Web Vitals budgets (LCP < 2.5s, INP < 200ms, CLS < 0.1).
- i18n-ready strings and locale-aware dates/numbers/currency if the product is multi-region.
- Component tests (Testing Library) for logic-heavy components; e2e for journeys.
