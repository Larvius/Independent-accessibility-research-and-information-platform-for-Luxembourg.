-- Supabase/PostgreSQL starter schema. Run in a new project, not production without review.
begin;
create table public.venues (
 id uuid primary key default gen_random_uuid(),
 name text not null, municipality text not null, category text not null,
 address text, source text not null check(source in ('Observed','Venue-reported')),
 observed_on date not null, features jsonb not null default '{}',
 notes text, published boolean not null default false
);
create table public.submissions (
 id uuid primary key default gen_random_uuid(),
 received_at timestamptz not null default now(),
 payload jsonb not null,
 status text not null default 'pending' check(status in ('pending','accepted','rejected'))
);
alter table public.venues enable row level security;
alter table public.submissions enable row level security;
revoke all on public.venues, public.submissions from anon, authenticated;
grant select on public.venues to anon, authenticated;
create policy read_published on public.venues for select to anon, authenticated using (published);
-- No public submission access or writes; future server endpoint must validate and rate limit.
commit;
