-- Planner 2027 : à exécuter une fois dans Supabase > SQL Editor > New query > Run

-- 1) Données du planner (une ligne par utilisateur)
create table if not exists public.planner_state (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.planner_state enable row level security;

create policy "planner_select_own" on public.planner_state for select to authenticated using (auth.uid() = user_id);
create policy "planner_insert_own" on public.planner_state for insert to authenticated with check (auth.uid() = user_id);
create policy "planner_update_own" on public.planner_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "planner_delete_own" on public.planner_state for delete to authenticated using (auth.uid() = user_id);

-- Synchronisation en direct entre iPhone, iPad et ordinateur
alter publication supabase_realtime add table public.planner_state;

-- 2) Historique de sécurité : un instantané au plus toutes les 6 h, 60 conservés
create table if not exists public.planner_state_history (
  id       bigint generated always as identity primary key,
  user_id  uuid not null references auth.users(id) on delete cascade,
  data     jsonb not null,
  saved_at timestamptz not null default now()
);
create index if not exists planner_history_user_idx on public.planner_state_history (user_id, saved_at desc);
alter table public.planner_state_history enable row level security;
create policy "history_select_own" on public.planner_state_history for select to authenticated using (auth.uid() = user_id);

create or replace function public.planner_snapshot() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from planner_state_history h where h.user_id = old.user_id and h.saved_at > now() - interval '6 hours') then
    insert into planner_state_history (user_id, data) values (old.user_id, old.data);
    delete from planner_state_history
      where user_id = old.user_id
        and id not in (select id from planner_state_history where user_id = old.user_id order by saved_at desc limit 60);
  end if;
  return new;
end $$;

drop trigger if exists planner_snapshot_trg on public.planner_state;
create trigger planner_snapshot_trg before update on public.planner_state
  for each row execute function public.planner_snapshot();

-- 3) Images (bucket privé, un dossier par utilisateur)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('planner-images', 'planner-images', false, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "images_select_own" on storage.objects for select to authenticated
  using (bucket_id = 'planner-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "images_insert_own" on storage.objects for insert to authenticated
  with check (bucket_id = 'planner-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "images_update_own" on storage.objects for update to authenticated
  using (bucket_id = 'planner-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "images_delete_own" on storage.objects for delete to authenticated
  using (bucket_id = 'planner-images' and (storage.foldername(name))[1] = auth.uid()::text);
