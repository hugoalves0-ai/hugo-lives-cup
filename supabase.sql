-- Hugo Lives Cup: banco de dados no Supabase
-- Cole tudo no SQL Editor do Supabase e clique em "Run".

-- Estado do campeonato (um documento só, id = 'main')
create table if not exists public.cup (
  id text primary key,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint cup_state_size check (octet_length(state::text) < 500000)
);

-- Inscrições: cada jogador tem uma linha, ligada ao login dele
create table if not exists public.inscricoes (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  constraint inscricao_size check (octet_length(data::text) < 20000)
);

-- Organizadores (você)
create table if not exists public.admins (
  user_id uuid primary key references auth.users on delete cascade
);

alter table public.cup enable row level security;
alter table public.inscricoes enable row level security;
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

create or replace function public.reg_open() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select (state->>'regOpen') is distinct from 'false' from public.cup where id = 'main'), true);
$$;

-- Campeonato: todo mundo lê, só organizador escreve
drop policy if exists cup_read on public.cup;
drop policy if exists cup_write on public.cup;
create policy cup_read on public.cup for select to anon, authenticated using (true);
create policy cup_write on public.cup for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Inscrições: todo mundo lê; cada um cria/edita só a sua (criar só com inscrições abertas);
-- o organizador pode apagar qualquer uma
drop policy if exists insc_read on public.inscricoes;
drop policy if exists insc_insert on public.inscricoes;
drop policy if exists insc_update on public.inscricoes;
drop policy if exists insc_delete on public.inscricoes;
create policy insc_read on public.inscricoes for select to anon, authenticated using (true);
create policy insc_insert on public.inscricoes for insert to authenticated with check (user_id = auth.uid() and public.reg_open());
create policy insc_update on public.inscricoes for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy insc_delete on public.inscricoes for delete to authenticated using (user_id = auth.uid() or public.is_admin());

-- Cada um só consegue ver se ele mesmo é organizador
drop policy if exists admins_self on public.admins;
create policy admins_self on public.admins for select to authenticated using (user_id = auth.uid());

-- Atualização ao vivo
do $$ begin
  alter publication supabase_realtime add table public.cup;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.inscricoes;
exception when duplicate_object then null; end $$;

-- DEPOIS de criar seu usuário em Authentication > Users, rode esta linha
-- trocando o e-mail pelo seu:
-- insert into public.admins (user_id) select id from auth.users where email = 'SEU_EMAIL_AQUI';
