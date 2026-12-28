-- Tabela de árbitros e vínculo opcional na tabela de jogos.
-- Execute este arquivo no SQL Editor do Supabase.

begin;

create table if not exists public.arbitros (
  id uuid primary key default gen_random_uuid(),
  user_id uuid default auth.uid() references auth.users(id) on delete set null,
  nome text not null,
  pais text,
  created_at timestamptz not null default now()
);

create unique index if not exists idx_arbitros_nome_lower
  on public.arbitros (lower(btrim(nome)));

alter table public.jogos
  add column if not exists arbitro_id uuid
    references public.arbitros(id) on delete restrict;

create index if not exists idx_jogos_arbitro_id
  on public.jogos (arbitro_id);

-- RLS aberta para anon e authenticated (padrão do projeto)
do $$
declare
  pol record;
begin
  for pol in
    select policyname
    from pg_policies
    where schemaname = 'public'
      and tablename = 'arbitros'
  loop
    execute format('drop policy if exists %I on public.arbitros', pol.policyname);
  end loop;

  alter table public.arbitros enable row level security;
  create policy arbitros_public_all
    on public.arbitros
    for all to anon, authenticated
    using (true) with check (true);
  grant select, insert, update, delete on table public.arbitros to anon, authenticated;
end
$$;

commit;
