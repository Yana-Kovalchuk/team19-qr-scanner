create table events (
  id serial primary key,
  title text not null,
  starts_at timestamptz not null,
  place text not null,
  capacity int not null
);
create table participants (
  id serial primary key,
  telegram_id bigint unique not null,
  full_name text not null,
  email text not null,
  phone text not null,
  created_at timestamptz default now()
);
create table registrations (
  id serial primary key,
  event_id int references events(id),
  participant_id int references participants(id),
  token uuid unique not null default gen_random_uuid(),
  status text not null default 'registered'
    check (status in ('registered','checked_in','cancelled')),
  created_at timestamptz default now(),
  checked_in_at timestamptz,
  checked_in_by text,
  reminder_24h_sent boolean default false,
  reminder_1h_sent boolean default false,
  unique (event_id, participant_id)
);
create table bot_state (
  telegram_id bigint primary key,
  step text, event_id int,
  full_name text, email text,
  updated_at timestamptz default now()
);
create table organizers (
  telegram_id bigint primary key,
  name text not null,
  pin text not null
);
create table error_log (
  id serial primary key,
  workflow text, node text, message text,
  created_at timestamptz default now()
);

-- тестові заходи: через 2 дні та сьогодні о 20:00 за Києвом
insert into events (title, starts_at, place, capacity) values
 ('Тестовий мітап', now() + interval '2 days', 'ауд. 101', 150),
 ('Демо сьогодні ввечері',
  ((now() at time zone 'Europe/Kyiv')::date + time '20:00') at time zone 'Europe/Kyiv',
  'ауд. 102', 150);

-- organizers: впишіть справжні telegram_id (дізнатися: @userinfobot) і свої PIN, тоді розкоментуйте
-- insert into organizers (telegram_id, name, pin) values
--  (ID, 'Ковтун Т.', 'PIN'), (ID, 'Учасник 2', 'PIN'),
--  (ID, 'Ковальчук Я.', 'PIN'), (ID, 'Штибель І.', 'PIN');
