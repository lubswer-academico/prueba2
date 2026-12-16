-- ============================================================
-- Esquema Supabase para App de Logística de Traslado de Autos
-- Ejecutar en: Supabase Dashboard -> SQL Editor -> New query
-- ============================================================

-- 1. Posiciones GPS del vehículo (enviadas cada 15 s)
create table if not exists public.vehicle_positions (
  id uuid primary key default gen_random_uuid(),
  trip_id text not null default 'trip_demo_1',
  latitude double precision not null,
  longitude double precision not null,
  recorded_at timestamptz not null default now()
);

create index if not exists idx_vehicle_positions_trip_time
  on public.vehicle_positions (trip_id, recorded_at desc);

-- 2. Eventos de frenado brusco y alertas (< 60 s)
create table if not exists public.braking_events (
  id uuid primary key default gen_random_uuid(),
  trip_id text not null default 'trip_demo_1',
  intensity double precision not null,
  latitude double precision,
  longitude double precision,
  sensor_mode text not null check (sensor_mode in ('real', 'simulated')),
  is_dangerous_alert boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_braking_events_trip_time
  on public.braking_events (trip_id, created_at desc);

-- 3. Mensajes de chat (humanos + mensajes del sistema)
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  trip_id text not null default 'trip_demo_1',
  sender_role text not null check (sender_role in ('driver', 'supervisor', 'system')),
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_chat_messages_trip_time
  on public.chat_messages (trip_id, created_at asc);

-- 4. Permisos SQL y Políticas RLS (sin manejo de cuentas / datos quemados para demo)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.vehicle_positions to anon, authenticated;
grant select, insert, update, delete on public.braking_events to anon, authenticated;
grant select, insert, update, delete on public.chat_messages to anon, authenticated;

alter table public.vehicle_positions enable row level security;
alter table public.braking_events enable row level security;
alter table public.chat_messages enable row level security;

drop policy if exists "anon_all_vehicle_positions" on public.vehicle_positions;
create policy "anon_all_vehicle_positions"
  on public.vehicle_positions for all to anon
  using (true) with check (true);

drop policy if exists "anon_all_braking_events" on public.braking_events;
create policy "anon_all_braking_events"
  on public.braking_events for all to anon
  using (true) with check (true);

drop policy if exists "anon_all_chat_messages" on public.chat_messages;
create policy "anon_all_chat_messages"
  on public.chat_messages for all to anon
  using (true) with check (true);

-- 5. Habilitar Supabase Realtime en las 3 tablas
alter publication supabase_realtime add table public.vehicle_positions;
alter publication supabase_realtime add table public.braking_events;
alter publication supabase_realtime add table public.chat_messages;
