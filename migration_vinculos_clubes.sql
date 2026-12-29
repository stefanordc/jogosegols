-- Vínculos salvos entre nomes colados de clubes e clubes cadastrados.
create table if not exists public.clube_vinculos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid default auth.uid() references auth.users(id) on delete set null,
  chave text not null unique,
  clube_id uuid not null references public.clubes(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists idx_clube_vinculos_clube
  on public.clube_vinculos (clube_id);

alter table public.clube_vinculos enable row level security;

drop policy if exists "clube_vinculos_public_all" on public.clube_vinculos;
create policy "clube_vinculos_public_all"
  on public.clube_vinculos
  for all to anon, authenticated using (true) with check (true);

grant select, insert, update, delete on table public.clube_vinculos to anon, authenticated;
