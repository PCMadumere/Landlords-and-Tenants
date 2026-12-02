# Backend handoff — Landlords and Tenants

## Architecture
- Next.js 15 App Router for pages, server actions and route handlers.
- Supabase Auth for Google OAuth.
- Supabase PostgreSQL with RLS for application data.
- Supabase Storage planned for property and profile media.
- Vercel hosting.

## Roles
- Visitor: browse approved properties.
- Tenant: profile, favourites and inspection requests.
- Landlord: manage own property listings and respond to inspection requests.
- Caretaker: same listing workflow, but production must add explicit property assignments and proof of authority.
- Admin: server-assigned role only; moderate listings and accounts.

## Viewing workflow
Property listing → tenant requests viewing → landlord approves/declines → tenant physically inspects → tenant and landlord agree directly → payment outside the platform. No reservation, payment, deposit, wallet or escrow features.

## Database
The migrations create/extend `profiles`, `properties`, `property_media`, `viewing_requests`, `favourites`, `property_reports` and `audit_logs`. The original migration must run first.

## Security rules
- RLS is enabled for marketplace tables.
- Public property reads are limited to approved listings and suitable availability states.
- Owners can create/manage their own listings; moderation must be server-side and admin-only.
- Tenants can create their own viewing requests; the database derives the landlord from the property record.
- Admin is never a public registration option.
- Do not expose service-role credentials to browser code.

## Outstanding work
Admin write actions, audit log event capture, storage buckets and policies, caretaker assignments, notifications, full profile controls, reports UI, and automated security tests remain before production launch.
