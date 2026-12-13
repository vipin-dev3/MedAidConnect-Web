# MedAidConnect Web Frontend

Next.js 16 + React 19 + TypeScript + Tailwind CSS v4 web interface for **MedAidConnect**.

See the root [README.md](../README.md) for architecture diagrams, quick-start instructions, and API references.

## Local Commands

```bash
cp .env.example .env.local
npm ci
npm run dev        # Start local dev server on http://localhost:3000
npm run lint       # Run ESLint
npm run typecheck  # Run TypeScript strict type checking
npm test           # Run unit tests
npm run build      # Build production bundle
```

## Role Portals

- `/` — Public landing portal, Medical Emergency Pool, Active Emergencies, and Blockchain Audit Ledger
- `/emergencies` — Public searchable & filterable emergency medical cases
- `/about` & `/contact` — Platform transparency overview & inquiry/feedback portal
- `/dashboard/donor` — Donor metrics, direct aid donations, history, and notifications
- `/dashboard/hospital` — Hospital case registration, document uploads, doctor signatures, and treatment settlement
- `/dashboard/review` — Review Administrator clinical verification & approval/rejection queue
- `/dashboard/admin` — Super Administrator governance, hospital onboarding approvals, pool allocations, and broadcast alerts
