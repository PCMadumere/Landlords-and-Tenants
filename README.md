# Landlords and Tenants

A Next.js 15 + Supabase rental marketplace. The initial market can be Awka, Anambra State, but the product brand is **Landlords and Tenants**.

## Current implemented scope

- Public home page reads approved, available property listings from Supabase.
- Google OAuth account entry for Tenant, Landlord and Caretaker.
- OAuth callback exchanges the code and attempts one-time role onboarding.
- Server-rendered dashboard with role-aware views.
- Landlords/caretakers can submit property listings for admin review.
- Tenants can request an inspection on an approved property.
- Landlords/caretakers can approve or decline requests for their own properties.
- No reservations, deposits, online payments or rent collection.
- Supabase RLS migration for properties, viewing requests, favourites, reports and audit-log read access.

## Requirements

- Node.js 20.9+
- Supabase project with Google provider configured
- Vercel (or another Next.js host)

## Local setup

1. Install dependencies: `npm install`
2. Copy `.env.example` to `.env.local`.
3. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` using the Supabase project values. Never put a service-role key in a `NEXT_PUBLIC_` variable.
4. Run the SQL migrations in `supabase/migrations/` in filename order. The original profiles migration must run before `202611180001_marketplace_core.sql`.
5. In Supabase Authentication → URL Configuration, set the local Site URL to `http://localhost:3000` and add `http://localhost:3000/auth/callback` as a redirect URL. Add your exact Vercel domain's `/auth/callback` URL too.
6. In Google Cloud OAuth settings, use the Supabase Auth callback URL as the authorised redirect URI (not your Next.js callback URL).
7. Start: `npm run dev`.

## Build and deploy

- `npm run build`
- Configure the two public Supabase variables in Vercel for each environment you deploy to.
- Push the project to the existing GitHub repository and deploy from the intended branch.

## Important limitations before production

This is a cleaned MVP foundation, not a fully production-certified marketplace. Before public launch, complete and test:

- Property image upload and private/public storage bucket policies.
- Admin UI actions to approve/reject/suspend properties and activate/deactivate users.
- Audit-log write triggers for every administrative action.
- Caretaker-to-property assignment/authority model.
- Tenant cancellation/completion workflows and landlord notification delivery.
- Search filters, pagination, favourites UI, reports UI and notifications.
- Profile editing, account deletion/data retention and abuse prevention.
- End-to-end tests and RLS tests using separate tenant, landlord and admin accounts.

Google OAuth verifies control of a Google account; it does not prove identity, property ownership or caretaker authority. A viewing request is not a reservation. All payments happen outside this platform after physical inspection and agreement.

## Existing repository

Keep the Git repository name `Landlords-and-Tenants`. Do not commit `.env.local`, credentials, `node_modules` or `.next`.
