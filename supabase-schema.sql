-- ============================================================
-- MindCash Studio — Supabase Schema
-- Ejecutar en Supabase SQL Editor
-- ============================================================

-- LEADS TABLE
create table if not exists leads (
  id uuid default gen_random_uuid() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  name text not null,
  email text not null unique,
  phone text,
  source text default 'landing' check (source in ('landing', 'instagram', 'whatsapp', 'direct', 'youtube')),
  status text default 'nuevo' check (status in ('nuevo', 'email_1', 'email_2', 'email_3', 'email_4', 'email_5', 'email_6', 'compro', 'frio')),
  score integer default 0,
  tags text[] default '{}',
  metadata jsonb default '{}'
);

-- EMAIL EVENTS TABLE
create table if not exists email_events (
  id uuid default gen_random_uuid() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  lead_id uuid references leads(id) on delete cascade,
  email_number integer not null check (email_number between 1 and 6),
  event text not null check (event in ('sent', 'opened', 'clicked', 'bounced', 'unsubscribed')),
  metadata jsonb default '{}'
);

-- CONVERSIONS TABLE
create table if not exists conversions (
  id uuid default gen_random_uuid() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  lead_id uuid references leads(id) on delete cascade,
  product text not null,
  amount_clp integer not null,
  status text default 'confirmed' check (status in ('pending', 'confirmed', 'refunded'))
);

-- INDEXES
create index if not exists leads_email_idx on leads(email);
create index if not exists leads_status_idx on leads(status);
create index if not exists leads_created_at_idx on leads(created_at desc);
create index if not exists email_events_lead_id_idx on email_events(lead_id);
create index if not exists conversions_lead_id_idx on conversions(lead_id);

-- ROW LEVEL SECURITY
alter table leads enable row level security;
alter table email_events enable row level security;
alter table conversions enable row level security;

-- PUBLIC: insert leads (from landing form)
create policy "Anyone can insert leads" on leads
  for insert with check (true);

-- SERVICE ROLE: full access (for API routes)
create policy "Service role full access leads" on leads
  for all using (auth.role() = 'service_role');

create policy "Service role full access email_events" on email_events
  for all using (auth.role() = 'service_role');

create policy "Service role full access conversions" on conversions
  for all using (auth.role() = 'service_role');

-- SEED DEMO DATA (optional - for demo purposes)
insert into leads (name, email, phone, source, status, score, created_at) values
  ('María González', 'maria@demo.cl', '+56912345601', 'instagram', 'compro', 85, now() - interval '15 days'),
  ('Jorge Rojas', 'jorge@demo.cl', '+56912345602', 'instagram', 'email_5', 72, now() - interval '12 days'),
  ('Camila Vásquez', 'camila@demo.cl', '+56912345603', 'landing', 'email_4', 61, now() - interval '10 days'),
  ('Andrés Muñoz', 'andres@demo.cl', '+56912345604', 'instagram', 'email_3', 45, now() - interval '8 days'),
  ('Valentina Torres', 'vale@demo.cl', '+56912345605', 'whatsapp', 'email_2', 30, now() - interval '6 days'),
  ('Felipe Castro', 'felipe@demo.cl', '+56912345606', 'landing', 'email_1', 20, now() - interval '4 days'),
  ('Daniela Herrera', 'dani@demo.cl', '+56912345607', 'instagram', 'email_6', 78, now() - interval '3 days'),
  ('Sebastián López', 'sebas@demo.cl', '+56912345608', 'youtube', 'compro', 90, now() - interval '2 days'),
  ('Catalina Ruiz', 'cata@demo.cl', '+56912345609', 'landing', 'nuevo', 10, now() - interval '1 day'),
  ('Matías Fernández', 'matias@demo.cl', '+56912345610', 'instagram', 'email_1', 22, now() - interval '6 hours')
on conflict (email) do nothing;
