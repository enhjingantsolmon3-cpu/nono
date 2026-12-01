-- Run this whole file once in Supabase: SQL Editor -> New query -> paste -> Run.
-- (The teacher password is set separately, see README step 3. Never put it in this file.)

create table if not exists picks (
  color_id   text primary key,            -- a color can only be claimed once
  name       text not null,
  name_key   text not null unique,        -- a name can only pick once (case-insensitive)
  created_at timestamptz not null default now()
);

create table if not exists settings (
  key   text primary key,
  value text not null
);

-- Lock both tables: the public key cannot read or write them directly.
alter table picks    enable row level security;
alter table settings enable row level security;

-- Everyone may see who picked what.
create or replace function get_picks() returns json
language sql security definer set search_path = public as $$
  select coalesce(json_object_agg(color_id, json_build_object('name', name)), '{}'::json) from picks;
$$;

-- The SERVER chooses the color. The lock stops two simultaneous spins from colliding.
create or replace function spin_pick(p_name text) returns json
language plpgsql security definer set search_path = public as $$
declare
  v_name  text := left(regexp_replace(trim(coalesce(p_name,'')), '\s+', ' ', 'g'), 40);
  v_color text;
  v_prev  text;
  v_all   text[] := array['red','orange','yellow','lime','green','teal','sky','blue','navy',
                          'purple','pink','maroon','brown','gold','gray','black','white'];
begin
  if v_name = '' then return json_build_object('error','name_required'); end if;

  perform pg_advisory_xact_lock(4242);

  select color_id into v_prev from picks where name_key = lower(v_name);
  if found then return json_build_object('error','already_picked','colorId',v_prev); end if;

  select c into v_color from unnest(v_all) c
   where c not in (select color_id from picks) order by random() limit 1;
  if v_color is null then return json_build_object('error','all_taken'); end if;

  insert into picks(color_id, name, name_key) values (v_color, v_name, lower(v_name));
  return json_build_object('colorId', v_color, 'name', v_name);
end $$;

-- Clears everyone's picks, but only with the right teacher password.
create or replace function reset_all(p_password text) returns json
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from settings
                 where key = 'teacher_hash' and value = extensions.crypt(coalesce(p_password,''), value)) then
    return json_build_object('error','wrong_password');
  end if;
  delete from picks where true;
  return json_build_object('ok', true);
end $$;
