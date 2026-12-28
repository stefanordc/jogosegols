-- Adiciona minutos jogados por atleta em jogo_jogadores e minuto do gol em jogo_gol_eventos.
-- Execute este arquivo no SQL Editor do Supabase.

begin;

alter table public.jogo_jogadores
  add column if not exists minutos_jogados integer
    check (minutos_jogados is null or minutos_jogados >= 0);

alter table public.jogo_gol_eventos
  add column if not exists minuto text;

commit;
