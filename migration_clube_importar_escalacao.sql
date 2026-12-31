-- Adiciona regra no cadastro de clubes para definir se a escalação é importada ao colar jogos
-- ou se deve ser preenchida manualmente (independente do campeonato).
-- Por padrão, todos os clubes existentes e novos ficam marcados como true (importar escalação).

alter table public.clubes
  add column if not exists importar_escalacao boolean not null default true;

update public.clubes
  set importar_escalacao = true
  where importar_escalacao is null;
