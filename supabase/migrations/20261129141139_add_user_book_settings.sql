-- Add per-user page-count setting for the study progress denominator.
-- Applied to Supabase project rpwfezjwdmrovqlxcfni on 2026-11-29.

create table public.user_book_settings (
  user_id uuid not null references auth.users(id) on delete cascade,
  book_slug text not null references public.books(slug) on delete cascade,
  printed_page_count integer not null check (printed_page_count > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, book_slug)
);

alter table public.user_book_settings enable row level security;

create policy "Users manage own book settings"
on public.user_book_settings
for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

revoke all on public.user_book_settings from anon, authenticated;
grant select, insert, update, delete on public.user_book_settings to authenticated;

create index user_book_settings_book_slug_idx
  on public.user_book_settings(book_slug);
