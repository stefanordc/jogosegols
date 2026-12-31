-- Adiciona suporte a disputa de pênaltis nas partidas.
-- O vencedor nos pênaltis (vencedor_penaltis_id) é independente do vencedor do jogo (vencedor_id).

alter table public.jogos
  add column if not exists penaltis boolean not null default false,
  add column if not exists gols_penalti_casa integer null,
  add column if not exists gols_penalti_fora integer null,
  add column if not exists vencedor_penaltis_id uuid null references public.clubes(id) on delete set null;
