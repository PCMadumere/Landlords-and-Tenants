# AWKA DIRECT
## Comprehensive Project Requirements
**Version 1.0 | 6 November 2026 | Initial market: Awka, Anambra State, Nigeria**

> This is the product and technical source of truth for designing, building, testing and launching Awka Direct. It incorporates the agreed product direction and the latest decisions: Tenant, Landlord and Caretaker roles only; no agents; Google is the only verification/sign-in route; verification may be skipped; unverified tenants are browse-only; unverified landlords/caretakers may submit listings, but listings remain clearly Not Verified and subject to review.

# 1. Executive summary
Awka Direct is an Awka-focused rental marketplace. It helps people discover accommodation, understand rent and known charges, assess what has actually been checked, and connect with landlords or caretakers to arrange viewings.

**Positioning:** the easiest and most trustworthy way to find rental accommodation directly in Awka. Compete on accurate local information, listing freshness, clear verification and useful property details—not the largest inventory.

**V1 product:** discovery + structured listings + room/unit inventory + verification status + viewing coordination + admin moderation.

# 2. Product goals and non-goals
## Goals
- Help tenants find real, currently available accommodation in Awka.
- Show rent and known additional charges clearly.
- Let landlords/caretakers create property and room listings with photos and supporting files.
- Give admins tools to review listings, handle reports and manage accounts.
- Make account, listing, property-evidence and availability statuses distinct.
- Deliver a responsive web product with a secure backend foundation.

## Explicitly out of scope for V1
- Rent payments, deposits, escrow, wallets or payment processing.
- Digital tenancy agreements, legal advice or guarantees.
- Agent registration, agent commissions or agent portfolio tools.
- Maintenance marketplace, movers, insurance, mortgages or accounting.
- Native mobile apps, AI recommendations or automated property valuation.
- Nationwide launch. Awka is the first market.

Do not add features just because large property portals have them. Every V1 feature must support discovery, trust, listing quality, viewing coordination or safe administration.

# 3. Roles and permissions
| Role | Can do | Restrictions |
|---|---|---|
| Visitor | Browse, search, filter and view public property details | No dashboard, viewing request or account-only actions |
| Tenant | Browse; Google verify; save favourites; request/track viewings; report listings; manage profile | If not Google-verified: browse only; no viewing request or gated contact action |
| Landlord | Create/edit own listings; add rooms; upload media/files; manage viewings and availability | Cannot approve own listing or alter verification records |
| Caretaker | Same listing workflow for properties they manage; manage room availability | Must declare authority/relationship; cannot approve own listing |
| Admin | Review listings, moderate reports, manage users and inspect audit history | Admin rights assigned server-side only; all sensitive actions audited |

A caretaker is not an agent. Require a declaration that they have permission to advertise/manage the property. Later, add formal landlord-to-caretaker property assignment so caretakers only manage assigned properties.

# 4. Verification and account lifecycle
**Google is the only agreed V1 verification/sign-in provider.** Do not add NIN, BVN, passport, driver's licence, manual ID upload or other identity-provider integrations unless the product owner approves a future policy change.

## Registration
1. Choose Tenant, Landlord or Caretaker.
2. Continue with Google or skip.
3. Store Google authentication state separately from role and property status.
4. Display `Google Verified` or `Not Verified`; never use a vague Verified badge.
5. Allow users to complete Google sign-in later from their profile.

| Account | If skipped | If Google verified |
|---|---|---|
| Tenant | Browse/search/view public listings only; no viewing requests or gated contact | Can use tenant features, subject to limits |
| Landlord | Can create drafts and submit listings; account/listing remains Not Verified | Can submit listings; Google does not prove ownership |
| Caretaker | Can create drafts and submit listings; authority still needs review | Can submit listings; Google does not prove authority |

## Keep four statuses separate
- **Account:** Not Verified / Google Verified.
- **Listing review:** Draft / Pending Review / Changes Requested / Approved / Rejected / Suspended.
- **Property evidence:** Not Reviewed / Evidence Reviewed / Property Checked (only when that check actually happened).
- **Availability:** Available / Needs Confirmation / Temporarily Unavailable / Rented.

> Google sign-in verifies the Google account/session within the implemented flow. It does not prove legal identity, property ownership, caretaker authority or that a property exists.

# 5. Core user journeys
## Tenant
1. Land on homepage and search without registering.
2. Filter by neighbourhood, property type, rent, bedrooms, bathrooms, amenities and availability.
3. Open property details; inspect photos, room options, rent/charges, approximate location, property ID and exact verification labels.
4. Select Request Viewing. If unverified, explain the restriction and offer Google sign-in; return to the selected property afterwards.
5. Verified tenant selects date/time and submits a request.
6. Landlord/caretaker accepts, proposes another time or declines.
7. Tenant tracks status and can provide structured post-viewing feedback.

## Landlord/caretaker
1. Register; Google verification is optional.
2. Dashboard clearly shows account and listing statuses.
3. Create property with location, property type, description, rent, charges, amenities and availability.
4. Add multiple rentable room/unit options, each with its own rent, count, features and photos.
5. Upload property images and optional supporting files with previews/progress.
6. Save draft or submit. Unverified submissions remain labelled Not Verified and enter review.
7. View admin decision and reason; edit/resubmit if required.
8. Manage viewings and reconfirm availability.
9. Mark rented or temporarily unavailable when status changes.

## Admin
1. Sign in through a protected admin account; never through a public role selector.
2. View queues and operational metrics.
3. Inspect listing, media, room options, submitter role and declared relationship.
4. Approve, reject with reason, request changes or suspend.
5. Review reports and resolve/dismiss/escalate.
6. Manage users and inspect audit history.

# 6. Screen and route inventory
| Area | Route/screen | Essential content/actions |
|---|---|---|
| Public | `/` | Brand, Awka search, primary CTA, neighbourhoods, latest approved listings, concise trust explanation |
| Public | `/properties` | Search, filters, sort, result count, pagination, empty/reset states |
| Public | `/properties/[propertyId]` | Gallery, ID, title, area, approximate map, rent/charges, amenities, room options, availability, verification breakdown, viewing CTA |
| Public | `/map` | Map/list toggle, approximate pins, clustering; can be phased if maps delay launch |
| Public | `/how-it-works` | Short tenant and landlord explanation |
| Auth | `/register` | Role selection, Google continue, skip, concise limits |
| Auth | `/login` | Google sign-in, retry/error, return-to-page handling |
| Tenant | `/tenant/dashboard` | Saved homes, viewing requests, profile/verification prompt |
| Tenant | `/tenant/favourites` | Saved cards, remove, unavailable state |
| Tenant | `/tenant/viewings` | Requested/accepted/alternative/declined/cancelled/completed |
| Tenant | `/tenant/profile` | Name, email, avatar, account status, preferences |
| Landlord | `/landlord/dashboard` | Listing counts, viewing requests, attention alerts |
| Landlord | `/landlord/properties` | Own listings, status, availability, last confirmed, edit/archive |
| Landlord | `/landlord/properties/new` | Property form, room builder, image/file upload, save/submit |
| Landlord | `/landlord/properties/[id]/edit` | Edit listing; sensitive edits may trigger re-review |
| Landlord | `/landlord/viewings` | Requests, accept/propose/decline, schedule |
| Caretaker | Same landlord routes | Only properties they own/manage or are assigned |
| Admin | `/admin` | KPIs, pending queue, reports, stale listings, recent actions |
| Admin | `/admin/properties` | Filter, inspect, approve/reject/request changes/suspend |
| Admin | `/admin/reports` | Reason, linked records, evidence, status, resolution |
| Admin | `/admin/users` | Search, role/status, suspend/reactivate |
| Admin | `/admin/audit-log` | Actor, action, record, timestamp, reason and before/after |

Every screen needs loading, empty, error, success and permission-denied states. No dead sidebar links, placeholder buttons or routes that do not exist.

# 7. Property, lodge and room model
A property is the parent record; rentable rooms/units are child records. This supports a lodge/hostel with multiple room categories and different rents.

## Property fields
- System-generated unique property ID, e.g. `AWK-IF-002481`.
- Title, description, property type, neighbourhood, landmark and address/directions.
- Approximate public latitude/longitude; restrict precise location.
- Rent amount and period; itemised known additional charges.
- Bedrooms, bathrooms, parking and structured amenities where relevant.
- Availability and last-confirmed timestamp.
- Submitter ID and declared relationship (landlord/caretaker).
- Separate account, review, evidence and availability statuses.

## Room/unit fields
- Room/unit name or type; description; rent and period.
- Available quantity; capacity/occupancy if relevant.
- Room-specific amenities, images and availability.
- Allow multiple room types under one lodge/hostel.
- Do not assume all rooms share the same rent or availability.
- Prevent negative available counts.
- Label illustrative/sample room images honestly; do not imply they depict the exact room unless they do.

# 8. Upload requirements
| Upload | Requirements |
|---|---|
| Profile photo | JPEG/PNG/WebP; preview/crop; size limit; replace/remove |
| Property photos | Multiple; preview; reorder; cover image; remove before submit |
| Room photos | Multiple per room/unit; preview and ordering |
| Supporting files | PDF/JPEG/PNG only for V1; show name, size and upload status |

Validate file content and extension, enforce size/count limits, reject executable/unexpected files, and show retry for failed uploads. Store files in object storage, not database rows. Use a public bucket/CDN only for approved public property media; keep supporting documents private and use short-lived signed URLs for admin review. Store metadata and storage paths in the database.

# 9. Search and property discovery
- Search Awka neighbourhood, property type, rent range and bedrooms.
- Filters: bathrooms, amenities, available now, verified property only and room/unit type.
- Sort: newest, recently confirmed, lowest rent, highest rent. Distance sort requires user-selected location/consent.
- Cards show price, area, type, bed/bath count, cover image, property ID, availability and exact verification labels.
- Detail page itemises known charges and displays a known total; clearly label unknown charges.
- Public map uses approximate location only. Exact directions are controlled.
- Use controlled neighbourhood records to avoid duplicate spellings.
- Mapbox can be added for map tiles/geocoding; list search must work if maps fail.

GPS/map location proves location only, not ownership.

# 10. Viewing and contact workflow
| Status | Meaning |
|---|---|
| Requested | Tenant submitted; owner/manager has not responded |
| Accepted | Proposed time accepted |
| Alternative Proposed | Owner/manager suggested another time; tenant must respond |
| Declined | Request declined, optional reason |
| Cancelled | Tenant or owner cancelled; record who |
| Completed | Viewing happened; feedback enabled |
| No-show/Disputed | Optional admin-reviewed outcome; not an automatic accusation |

Only Google-verified tenants can request viewings under the agreed policy. Rate-limit requests and prevent duplicate active requests. Use Africa/Lagos time. Keep private contact details hidden from anonymous visitors. Record a snapshot of title, rent, charges and availability at request time. Offer a share-viewing-details action for a trusted contact.

# 11. Availability and listing freshness
Stale inventory damages trust. Require availability reconfirmation.

1. Ask landlord/caretaker to confirm every 14 days (configurable).
2. Send a reminder before expiry and another when overdue.
3. Show `Availability needs confirmation` after the reminder threshold.
4. Hide/unpublish after 30 days without confirmation (configurable).
5. Reconfirmation restores visibility if listing is otherwise approved.
6. Mark rented/unavailable immediately when status changes.
7. Record every change in property history.

Recommended publication rule: unverified submissions remain private and Pending Review until approved. If the business chooses to display them, show a prominent Not Verified label and do not rank them as verified.

# 12. Frontend engineering requirements
- Next.js + TypeScript + Tailwind CSS.
- Reusable components, typed service/data layer and central validation schemas.
- Mobile-first responsive layouts; accessible navigation, semantic HTML, keyboard focus, labels, alt text and readable contrast.
- Typography: body text generally at least 16px; labels 14–16px; buttons 15–16px; readable line-height. Avoid tiny helper text.
- Use skeletons/loading states, useful errors, retry actions and empty states.
- Image optimisation, lazy loading, responsive sizes and compressed thumbnails.
- Route guards improve UX but are not the security boundary.
- Environment variables for configuration; never expose service-role keys or secrets in browser code.
- Track errors and essential product events without unnecessary personal data.

Suggested code organisation: `app/(public)`, `app/(auth)`, `app/tenant`, `app/landlord`, `app/caretaker`, `app/admin`, `components`, `features`, `lib/supabase`, `lib/validation`, `types`, `services`, `tests`.

# 13. Backend architecture and integrations
**Recommended stack:** Next.js + Supabase Auth + PostgreSQL + Supabase Storage + Row Level Security. Use Next.js server actions/route handlers for privileged workflows. A separate Express backend is not required initially.

| Component | V1 decision | Purpose |
|---|---|---|
| Google OAuth | Required | Only agreed sign-in route |
| Supabase Auth | Required | Authentication/session |
| PostgreSQL | Required | Relational data |
| Supabase Storage | Required | Profile, property and private document files |
| RLS | Required | Enforce row-level permissions |
| Email provider | Recommended | Viewing and moderation notices |
| Mapbox | Optional/phased | Map, geocoding, approximate pins |
| Analytics | Recommended | Search and conversion funnel |
| Error monitoring | Recommended | Production diagnostics |
| WhatsApp link | Optional | Contact convenience, not verification |
| Payment gateway | Not V1 | No rental/platform payments |

## Backend action/API groups
- Auth/profile: current profile, update profile, role onboarding, verification state.
- Properties: create draft, update own, submit, public search/detail, archive.
- Rooms: create/update/delete room under owned/assigned property.
- Media: upload intent, confirm upload, delete own unsubmitted media.
- Admin: review queue, approve, reject, request changes, suspend, reports, users.
- Viewings: create, list, accept, propose time, decline, cancel, complete.
- Favourites/reports: add/remove favourite, create report.
- Availability: confirm, mark rented/unavailable, scheduled stale-listing job.

# 14. Database model
| Table | Purpose / key fields |
|---|---|
| `profiles` | auth user ID, name, role, avatar path, optional phone, Google status, account status |
| `properties` | property ID/code, submitter, declared relationship, title, type, neighbourhood, location, rent, charges, availability, review/evidence status, last confirmed |
| `property_units` | property ID, unit type/name, rent, period, available count, capacity, status |
| `media_assets` | owner, property/unit, storage path, media type, visibility, order, cover flag |
| `property_documents` | property, uploader, private path, type, review status, reviewer, retention metadata |
| `viewing_requests` | property/unit, tenant, manager, requested/proposed time, status, message, property snapshot |
| `favourites` | user ID, property ID, created time; unique pair |
| `reports` | reporter, property/user, reason, evidence, status, assigned admin, resolution |
| `verification_records` | subject, check type, status, source, reviewer, timestamp, notes |
| `notifications` | recipient, type, payload, read time |
| `property_history` | actor, property, event, before/after, reason, timestamp |
| `audit_logs` | actor, action, entity, before/after, timestamp |
| `neighbourhoods` | controlled Awka neighbourhood names/slugs |

Use a parent property and child rentable units. Use numeric NGN amounts and explicit rent periods. Store timestamps in UTC and render in `Africa/Lagos`. Add foreign keys, uniqueness constraints and indexes. Never store large file binaries in database rows.

# 15. Security, privacy and trust
- Enable RLS on every user-facing table; default deny.
- Tenant reads public approved listings and only their own profile, favourites and viewing requests.
- Landlord/caretaker manages only own or explicitly assigned property records.
- Admin role is assigned through a protected server-side process; never trust browser role values.
- Supporting documents are private; use short-lived signed URLs.
- Validate server-side; rate-limit login, viewings, reports and uploads.
- Prevent IDOR, stored XSS and unsafe redirects.
- Use HTTPS, secure session handling, safe OAuth callback allowlists and CSRF protection where applicable.
- Audit admin approvals/rejections, suspensions, role changes and status changes.
- Publish privacy notice, terms, acceptable-use/reporting policy and data retention/deletion process.
- Collect minimum personal data. Do not collect NIN/BVN or ID documents under the current Google-only policy.
- Back up database, test restoration and rotate compromised secrets.
- Obtain Nigerian legal/privacy review before public launch. Do not represent the platform as legal adviser or guarantor.

# 16. Edge cases and expected behaviour
| Edge case | Expected behaviour |
|---|---|
| User skips Google | Tenant browse-only; landlord/caretaker can draft/submit; statuses remain Not Verified |
| OAuth cancelled/fails | Retry or continue limited; never mark verified |
| Duplicate email/account | Resolve safely; never silently merge identities |
| User changes role | No self-service privilege escalation; admin/support review and audit |
| Caretaker loses authority | Revoke assignment and edit access |
| Missing required fields/photos | Block submission, identify errors, preserve draft |
| Upload interrupted | Retry; do not mark complete until storage confirms |
| Invalid/oversized file | Reject with clear allowed formats/limits |
| Duplicate photos/property | Flag for review; do not automatically accuse |
| Listing rejected | Show reason and allow correction/resubmission |
| Approved listing materially edited | Re-review price, location, property type or authority changes |
| Property rented with pending viewings | Stop new requests and notify/cancel affected requests |
| Two tenants request same time | Prevent false booking guarantee; owner accepts one or proposes alternatives |
| Repeated tenant requests | Rate-limit and prevent duplicate active requests |
| Owner does not respond | Expire after defined period and notify tenant |
| Availability expires | Remind, warn, then hide |
| Price changes | Preserve history and request-time snapshot; notify active request holders |
| Property reported | Queue for admin; remove immediately only under defined urgent-risk policy |
| Admin suspends user | Block protected actions; apply listing policy; retain records |
| Admin error | Allow authorised reversal with reason; never erase audit trail |
| Maps unavailable | Fall back to area/landmark; search remains usable |
| Email provider unavailable | Persist action; retry notification asynchronously |
| Database unavailable | Show error/retry; never claim write succeeded |
| Mobile/slow network | Show progress; prevent duplicate submits |
| Exact location privacy | Approximate public pin; controlled full directions |

# 17. Admin operations and moderation
- Bootstrap the first admin securely; no public admin registration.
- Queue filters: status, neighbourhood, landlord/caretaker, submission date and age.
- Review checklist: completeness, charges, images, duplicate indicators, location plausibility, declared authority, reports and consistency.
- Approval means only that defined platform checks were completed; it is not a legal title certificate.
- Rejection/request-changes requires a reason and optional notes.
- Allow urgent unpublish for suspected fraud/safety; record reason and notify affected users.
- Provide appeal/re-review path.
- Track queue age and review SLA; target one business day only if staffing supports it.

# 18. Monetisation
## Phase 1: launch
- Free basic landlord/caretaker listings.
- Free tenant browsing and search.
- Do not charge tenants to request viewings at launch.
- Focus on genuine inventory, trust, freshness and successful connections.

## Phase 2: visibility and landlord tools
| Revenue stream | Model | Guardrail |
|---|---|---|
| Featured listing | Paid promotion for a fixed period | Label Sponsored/Featured; payment never overrides moderation |
| Landlord subscription | Monthly plan for multiple listings, insights and team tools | Keep a useful free tier |
| Media service | Optional paid photography/video/listing assistance | Clear deliverables; no guaranteed approval |
| Property inspection service | Fee for an actual documented inspection, if operationally deliverable | Never sell a badge; disclose exactly what was checked |
| Local partnerships | Relevant moving, internet, furniture or utility partners | Disclose commercial relationships; avoid intrusive ads |

## Phase 3: transaction layer
Only after demand, trust, legal and operational readiness: payment facilitation through licensed providers, receipts, reminders, agreement workflow with legal partners, maintenance marketplace.

Do not rely on commission from offline rentals in V1. Users can transact directly; forcing attribution can damage trust. Early value is successful landlord-tenant connections.

# 19. Launch and growth operations
- Recruit supply before spending heavily on tenant acquisition.
- Start with Awka neighbourhoods such as Ifite, Okpuno, Agu-Awka, Amawbia, Ngozika, Udoka, Aroma and UNIZIK axis; validate local naming.
- Aim for 50–100 quality listings as an initial target, but never publish unreviewed listings just to hit a number.
- Use a field checklist: photos, area/landmark, rent, charges, room count, availability and permission to advertise.
- Give landlords a short photo/listing guide.
- Reach tenants through student/community groups, campus networks, local organisations and local search content.
- Prepare playbooks for listing review, fraud reports, availability reminders, account recovery, privacy requests, backups and incident response.

# 20. Scalability
Start as a **modular monolith**: one Next.js application and managed Supabase/PostgreSQL. Do not start with microservices.

- Add indexes for review status, availability, neighbourhood, type, rent, bedrooms, last confirmed and published date.
- Use cursor pagination and bounded queries.
- Generate responsive image variants and thumbnails; serve via CDN/object storage.
- Use scheduled/background jobs for stale listings, reminders, notification retries and analytics aggregation.
- Use transactions for multi-record status changes.
- Separate public listing data from private profile/document data.
- Cache public pages and invalidate when price/status/media changes.
- Monitor database load, API latency, storage, upload failures and error rates.

**Growth path:** Awka pilot → add regions/cities through data configuration → optimise indexes/cache/media → introduce queues/search service/read replicas only when measured scale requires them. Build schema for future multi-city support, but keep launch operations Awka-only.

# 21. Analytics and success measures
**North-star metric:** successful landlord-to-tenant connections—completed viewings that result in a rental when parties voluntarily report the outcome. Never infer a rental solely from a viewing.

| Funnel | Metrics |
|---|---|
| Supply | Approved live properties, active landlords/caretakers, listing completeness |
| Discovery | Searches, result click-through, property views, no-result searches by area |
| Trust | Current availability %, report rate, stale listing %, rejection rate, verification coverage |
| Conversion | Views → viewing requests → accepted → completed → reported rentals |
| Operations | Review time, report resolution time, upload failure, stale listings |
| Retention | Returning tenants, landlord activity, availability reconfirmation |

The source plan's suggested targets—100 verified properties, 50+ landlords, 500+ tenants and 100+ viewing requests—are aspirations, not proof of product-market fit. Completed viewings and confirmed rental outcomes matter more than registrations.

# 22. Testing and release acceptance criteria
## Must-pass functional tests
- Visitor can search/filter/sort and view accurate details/status.
- Unverified tenant can browse but cannot request a viewing or use gated contact.
- Google-verified tenant can create, cancel and track a viewing.
- Landlord/caretaker can create drafts, add room options, upload media/files and submit.
- Unverified submissions remain clearly Not Verified and follow the publication policy.
- Users can edit only own/assigned properties.
- Admin can review, approve, reject, request changes, suspend/reactivate with audit records.
- Reports can be created and resolved.
- Rented/unavailable properties disappear from available search; affected viewings are handled.
- Stale listings are reminded and hidden at configured thresholds.
- No dead links, broken routes or placeholder buttons.
- Mobile and desktop layouts work.
- Invalid uploads are rejected; private files stay private.
- RLS tests prove users cannot read/change another user's private data or elevate roles.

## Non-functional release checks
- No uncaught console errors on core journeys.
- Server-side validation and useful errors.
- Search remains usable if maps/email are unavailable.
- Database backup and restore test complete.
- Admin actions auditable.
- Terms, privacy, support and report policies published.
- No secrets in frontend bundles or repository history.

# 23. Delivery priorities
| Priority | Scope | Release gate |
|---|---|---|
| P0 Launch blocker | Responsive marketplace, search/details, Google OAuth, role permissions, property/room forms, uploads, admin review, reports, viewings, freshness, RLS, backups | Core tests pass; no known critical security issue |
| P1 After launch | Map split view, neighbourhood insights, refined notifications, caretaker assignment, advanced moderation, structured feedback | Core marketplace stable |
| P2 Growth | Featured listings, subscriptions, media service, multi-city configuration, fraud detection/search upgrades | Based on demand and measured bottlenecks |
| P3 Later | Payments, agreements, receipts, maintenance partners | Separate legal/compliance review |

For a Saturday launch, reduce scope rather than weaken security. If OAuth, RLS, private uploads, admin protection or moderation are not ready, launch a controlled pilot with manual onboarding—not a supposedly production-secure public service.

# 24. Decisions to lock before implementation
1. Recommended: unverified landlord/caretaker listings remain private Pending Review until admin approval. If publicly shown, display Not Verified prominently.
2. Define Google verification as Google OAuth sign-in/account session only unless a separate Google identity product is explicitly selected. Do not claim legal identity verification.
3. Caretakers may submit listings but must declare authority; add formal assignment workflow.
4. Decide whether tenant phone is optional or required for viewing coordination; collect only if needed.
5. Decide whether WhatsApp contact is enabled after tenant verification or all contact goes through viewing requests.
6. Map is recommended as phased; list search must launch independently.
7. Document exactly what admin checks mean before using Property Verified wording.

# 25. Final product definition
> Awka Direct is an Awka-focused rental marketplace where tenants discover accommodation and understand listing trust status, while landlords and caretakers publish structured property and room information, manage availability and coordinate viewings.

V1 succeeds when a tenant can find suitable, currently available accommodation, understand rent and known charges, see what has genuinely been checked, request a viewing when eligible and connect safely with the responsible landlord/caretaker—while admins keep inventory accurate.
