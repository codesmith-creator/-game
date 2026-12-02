-- Voxa messenger schema (profiles, chats, messages, admin settings, call signaling)

create table if not exists profiles (
  user_id      text primary key,
  username     text not null unique,
  display_name text not null,
  about        text not null default 'Hey there! I am using Voxa.',
  avatar_color text not null default '#00a884',
  avatar_url   text,
  is_admin     boolean not null default false,
  created_at   timestamptz not null default now()
);

create index if not exists profiles_username_idx on profiles (username);

create table if not exists site_settings (
  id              integer primary key check (id = 1),
  site_name       text not null default 'Voxa',
  logo_url        text,
  theme           text not null default 'dark',
  time_format     text not null default '12h',
  privacy_text    text not null default 'Messages stay on Voxa. Only the admin can view, restore, or edit deleted messages. Calls are peer-to-peer.',
  security_text   text not null default 'Voxa uses signed sessions, hashed passwords, and membership checks on every conversation. Deleted messages are hidden from everyone except the admin.',
  allow_calls     boolean not null default true,
  allow_voice     boolean not null default true,
  allow_signups   boolean not null default true,
  updated_at      timestamptz not null default now()
);

insert into site_settings (id) values (1) on conflict (id) do nothing;

create table if not exists conversations (
  id          text primary key,
  type        text not null check (type in ('direct', 'group')),
  name        text,
  created_by  text not null,
  created_at  timestamptz not null default now()
);

create table if not exists conversation_members (
  conversation_id text not null references conversations (id) on delete cascade,
  user_id         text not null,
  last_read_at    timestamptz,
  joined_at       timestamptz not null default now(),
  primary key (conversation_id, user_id)
);

create index if not exists conversation_members_user_idx on conversation_members (user_id);

create table if not exists messages (
  id               text primary key,
  conversation_id  text not null references conversations (id) on delete cascade,
  sender_id        text not null,
  type             text not null default 'text' check (type in ('text', 'voice', 'system', 'call')),
  body             text not null default '',
  voice_data       text,
  created_at       timestamptz not null default now(),
  edited_at        timestamptz,
  deleted_at       timestamptz,
  deleted_by       text
);

create index if not exists messages_convo_created_idx on messages (conversation_id, created_at);
create index if not exists messages_deleted_idx on messages (deleted_at) where deleted_at is not null;

create table if not exists call_signals (
  id         bigserial primary key,
  to_user    text not null,
  from_user  text not null,
  call_id    text not null,
  payload    jsonb not null,
  created_at timestamptz not null default now()
);

create index if not exists call_signals_inbox on call_signals (to_user, id);
