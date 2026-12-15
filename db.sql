-- =========================================================================
-- CoupleMadness Supabase Database Schema & Seed Data
-- =========================================================================

-- 1. Profiles Table
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  display_name text not null,
  role text not null check (role in ('male', 'female')),
  avatar_url text,
  cover_url text,
  is_connected boolean default false,
  connected_partner_name text,
  connected_since timestamp with time zone,
  created_at timestamp with time zone default now()
);

alter table public.profiles enable row level security;

create policy "Users can view partner profile" on public.profiles
  for select using (true);

create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

-- 2 Dummy Entries for Profiles
insert into public.profiles (display_name, role, avatar_url, cover_url, is_connected, connected_partner_name, connected_since)
values 
  ('Arjun', 'male', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=400&q=80', 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=1200&q=80', true, 'Priya', '2024-02-14 00:00:00+00'),
  ('Priya', 'female', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80', 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80', true, 'Arjun', '2024-02-14 00:00:00+00');


-- 2. Plans Table
create table if not exists public.plans (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  time_label text not null,
  status text not null default 'pending',
  is_request boolean default false,
  requested_by text,
  request_status text default 'pending',
  reason_note text,
  color text default '#E8445A',
  icon_name text default 'event',
  created_at timestamp with time zone default now()
);

alter table public.plans enable row level security;
create policy "Couple can manage plans" on public.plans for all using (true);

-- 2 Dummy Entries for Plans
insert into public.plans (title, description, time_label, status, is_request, requested_by, request_status, color, icon_name)
values 
  ('Sunset Beach Walk', 'Stroll along the shoreline and collect seashells.', '2026-06-15 • 18:30', 'pending', false, null, 'accepted', '#E8445A', 'walk'),
  ('Cook Homemade Pasta', 'Try making ravioli from scratch together.', '2026-06-16 • 20:00', 'pending', true, 'male', 'pending', '#27AE60', 'dinner');


-- 3. Challenges Table
create table if not exists public.challenges (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  scheduled_time text not null,
  reward_or_stake text,
  status text not null default 'invited',
  challenged_by text,
  proof_moment_id text,
  created_at timestamp with time zone default now()
);

alter table public.challenges enable row level security;
create policy "Couple can manage challenges" on public.challenges for all using (true);

-- 2 Dummy Entries for Challenges
insert into public.challenges (title, description, scheduled_time, reward_or_stake, status, challenged_by)
values 
  ('No-Phone Cozy Dinner', 'Put phones in another room for 2 full hours during dinner.', 'Tonight, 8:00 PM', 'Winner picks weekend brunch spot', 'invited', 'female'),
  ('10k Steps Sunset Walk', 'Complete 10,000 steps before dusk.', 'Tomorrow, 5:00 PM', 'Loser gives a 20-min shoulder massage', 'accepted', 'male');


-- 4. Life Goals Table
create table if not exists public.life_goals (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  target_date text not null,
  description text,
  visibility text not null default 'open' check (visibility in ('open', 'surprise')),
  created_by text not null,
  status text not null default 'in_progress',
  proof_moment_id text,
  created_at timestamp with time zone default now()
);

alter table public.life_goals enable row level security;
create policy "Couple can view life goals" on public.life_goals for all using (true);

-- 2 Dummy Entries for Life Goals
insert into public.life_goals (title, category, target_date, description, visibility, created_by, status)
values 
  ('Trip to Santorini', 'Travel', 'Summer 2027', 'Spend 10 days exploring the islands and watching sunsets.', 'open', 'male', 'in_progress'),
  ('Adopt a Golden Retriever Puppy', 'Milestone', 'Spring 2028', 'Surprise puppy adoption for our anniversary!', 'surprise', 'female', 'in_progress');


-- 5. Moments Table
create table if not exists public.moments (
  id uuid primary key default gen_random_uuid(),
  author_name text not null,
  author_avatar text,
  text text not null,
  image_url text,
  location_tag text,
  linked_type text,
  linked_id text,
  linked_title text,
  proof_status text,
  proof_submitted_by text,
  proof_timestamp text,
  likes_count integer default 0,
  is_liked boolean default false,
  created_at timestamp with time zone default now()
);

alter table public.moments enable row level security;
create policy "Couple can manage moments" on public.moments for all using (true);

-- 2 Dummy Entries for Moments
insert into public.moments (author_name, author_avatar, text, image_url, location_tag, linked_type, linked_title, proof_status)
values 
  ('Priya', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80', 'Morning walk together in the park! 🌸', 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=800&q=80', 'Oakwood Park', 'plan', 'Morning walk', 'verified'),
  ('Arjun', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=400&q=80', 'Successfully baked our first sourdough loaf!', 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80', 'Home Kitchen', 'challenge', 'Bake Something From Scratch', 'verified');


-- 6. Chat Messages Table
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  sender_role text not null check (sender_role in ('male', 'female')),
  text text not null,
  timestamp_label text not null,
  is_liked boolean default false,
  attachment_type text,
  attachment_title text,
  attachment_subtitle text,
  attachment_url text,
  created_at timestamp with time zone default now()
);

alter table public.chat_messages enable row level security;
create policy "Couple can chat" on public.chat_messages for all using (true);

-- 2 Dummy Entries for Chat Messages
insert into public.chat_messages (sender_role, text, timestamp_label, attachment_type, attachment_title)
values 
  ('male', 'Hey love! Are we still on for our dinner date tonight? 🍷', '10:14 AM', null, null),
  ('female', 'Yes absolutely! Can not wait to see you ❤️', '10:15 AM', 'music', 'Endless Love - Lionel Richie');
