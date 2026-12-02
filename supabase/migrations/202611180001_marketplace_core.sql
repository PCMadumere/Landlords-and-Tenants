-- Core marketplace schema for Landlords and Tenants.
-- Apply after 202611060001_profiles_and_roles.sql and before enabling production traffic.
alter table public.profiles add column if not exists is_active boolean not null default true;
alter table public.profiles add column if not exists role_selected boolean not null default false;
alter table public.profiles add column if not exists deactivated_at timestamptz;
alter table public.profiles add column if not exists deactivation_reason text;

create table if not exists public.properties (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references public.profiles(id) on delete restrict,
 title text not null check (length(trim(title)) between 4 and 140),
 area text not null,
 address text,
 property_type text not null,
 annual_rent numeric(14,2) not null check (annual_rent > 0),
 description text,
 status text not null default 'pending_review' check (status in ('draft','pending_review','changes_requested','approved','rejected','suspended')),
 availability text not null default 'available' check (availability in ('available','needs_confirmation','temporarily_unavailable','rented')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists properties_public_search_idx on public.properties(status,availability,created_at desc);
create index if not exists properties_owner_idx on public.properties(owner_id,created_at desc);

create table if not exists public.property_media (
 id uuid primary key default gen_random_uuid(),
 property_id uuid not null references public.properties(id) on delete cascade,
 storage_path text not null,
 alt_text text,
 created_at timestamptz not null default now()
);

create table if not exists public.viewing_requests (
 id uuid primary key default gen_random_uuid(),
 property_id uuid not null references public.properties(id) on delete restrict,
 tenant_id uuid not null references public.profiles(id) on delete restrict,
 landlord_id uuid not null references public.profiles(id) on delete restrict,
 preferred_at timestamptz not null,
 status text not null default 'pending' check (status in ('pending','approved','declined','cancelled','completed')),
 message text,
 responded_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists viewing_tenant_idx on public.viewing_requests(tenant_id,created_at desc);
create index if not exists viewing_landlord_idx on public.viewing_requests(landlord_id,created_at desc);

create table if not exists public.favourites (
 tenant_id uuid not null references public.profiles(id) on delete cascade,
 property_id uuid not null references public.properties(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(tenant_id,property_id)
);
create table if not exists public.property_reports (
 id uuid primary key default gen_random_uuid(),
 property_id uuid not null references public.properties(id) on delete cascade,
 reporter_id uuid not null references public.profiles(id) on delete restrict,
 reason text not null,
 details text,
 status text not null default 'open' check(status in ('open','investigating','resolved','dismissed')),
 created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
 id bigint generated always as identity primary key,
 actor_id uuid references public.profiles(id) on delete set null,
 action text not null,
 target_type text not null,
 target_id text,
 details jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);

-- Always derive the landlord from the selected property, never from client input.
create or replace function public.set_viewing_landlord()
returns trigger language plpgsql security definer set search_path = '' as $$
declare property_owner uuid;
begin
 select owner_id into property_owner from public.properties where id = new.property_id and status = 'approved' and availability = 'available';
 if property_owner is null then raise exception 'Property is not available for viewing'; end if;
 new.landlord_id := property_owner;
 return new;
end; $$;
drop trigger if exists viewing_landlord_before_insert on public.viewing_requests;
create trigger viewing_landlord_before_insert before insert on public.viewing_requests for each row execute function public.set_viewing_landlord();

-- Role choice can be made once only. Admin cannot be selected through this function.
create or replace function public.set_my_initial_role(requested_role text)
returns void language plpgsql security definer set search_path = '' as $$
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if requested_role not in ('tenant','landlord','caretaker') then raise exception 'Invalid account role'; end if;
 update public.profiles set role=requested_role, role_selected=true, updated_at=now()
 where id=auth.uid() and is_active=true and role_selected=false and role <> 'admin';
 if not found then raise exception 'Role has already been selected or account is unavailable'; end if;
end; $$;
revoke all on function public.set_my_initial_role(text) from public;
grant execute on function public.set_my_initial_role(text) to authenticated;

alter table public.properties enable row level security;
alter table public.property_media enable row level security;
alter table public.viewing_requests enable row level security;
alter table public.favourites enable row level security;
alter table public.property_reports enable row level security;
alter table public.audit_logs enable row level security;


-- Listing owners cannot approve, reject or suspend their own listings.
create or replace function public.guard_property_moderation()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if auth.uid() is not null and not public.is_current_user_admin() then
   if new.owner_id <> old.owner_id then raise exception 'Property ownership cannot be changed here'; end if;
   if new.status <> old.status then raise exception 'Only administrators can change listing review status'; end if;
 end if;
 return new;
end; $$;
drop trigger if exists properties_moderation_guard on public.properties;
create trigger properties_moderation_guard before update on public.properties for each row execute function public.guard_property_moderation();

-- Public visitors can read approved and available listings only.
drop policy if exists properties_public_read on public.properties;
create policy properties_public_read on public.properties for select using (status='approved' and availability in ('available','needs_confirmation'));
drop policy if exists properties_owner_read on public.properties;
create policy properties_owner_read on public.properties for select to authenticated using (owner_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
drop policy if exists properties_owner_insert on public.properties;
create policy properties_owner_insert on public.properties for insert to authenticated with check(owner_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.is_active and p.role in ('landlord','caretaker')));
drop policy if exists properties_owner_update on public.properties;
create policy properties_owner_update on public.properties for update to authenticated using(owner_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin')) with check(owner_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

create policy media_public_read on public.property_media for select using(exists(select 1 from public.properties p where p.id=property_id and p.status='approved'));
create policy media_owner_manage on public.property_media for all to authenticated using(exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid())) with check(exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid()));

create policy viewing_tenant_read on public.viewing_requests for select to authenticated using(tenant_id=auth.uid() or landlord_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
create policy viewing_tenant_insert on public.viewing_requests for insert to authenticated with check(tenant_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='tenant' and p.is_active));
create policy viewing_landlord_update on public.viewing_requests for update to authenticated using(landlord_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin')) with check(landlord_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

create policy favourites_owner_all on public.favourites for all to authenticated using(tenant_id=auth.uid()) with check(tenant_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='tenant' and p.is_active));
create policy reports_insert_self on public.property_reports for insert to authenticated with check(reporter_id=auth.uid());
create policy reports_admin_read on public.property_reports for select to authenticated using(exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
create policy audit_admin_read on public.audit_logs for select to authenticated using(exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

-- SECURITY DEFINER helper avoids recursive profile RLS checks.
create or replace function public.is_current_user_admin() returns boolean
language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin' and p.is_active);
$$;
revoke all on function public.is_current_user_admin() from public;
grant execute on function public.is_current_user_admin() to authenticated;
-- Profile access: users may read their own profile; admins may read all profiles.
drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles for select to authenticated using(id=auth.uid() or public.is_current_user_admin());
