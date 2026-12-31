-- Permite definir no cadastro do campeonato se ele aceita clubes de outros países
-- ou somente clubes do país (ou região) do campeonato.
-- Já habilita a opção para a MLS.

alter table public.campeonatos
  add column if not exists permitir_clubes_outro_pais boolean not null default false;

update public.campeonatos
  set permitir_clubes_outro_pais = true
  where lower(btrim(nome)) = 'mls';
