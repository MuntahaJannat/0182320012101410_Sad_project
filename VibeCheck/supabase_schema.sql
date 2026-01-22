-- Enable RLS
alter table auth.users enable row level security;

-- Create users table (public profile)
create table public.users (
  id uuid references auth.users not null primary key,
  email text,
  name text,
  role text check (role in ('admin', 'student'))
);

-- Enable RLS on users
alter table public.users enable row level security;
create policy "Public profiles are viewable by everyone." on public.users for select using (true);
create policy "Users can insert their own profile." on public.users for insert with check (auth.uid() = id);
create policy "Users can update their own profile." on public.users for update using (auth.uid() = id);

-- Create events table
create table public.events (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text,
  date timestamp with time zone not null,
  time text,
  location text,
  created_by uuid references public.users(id)
);

-- Enable RLS on events
alter table public.events enable row level security;
create policy "Events are viewable by everyone." on public.events for select using (true);
create policy "Admins can insert events." on public.events for insert with check (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);
create policy "Admins can update events." on public.events for update using (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);
create policy "Admins can delete events." on public.events for delete using (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);

-- Create registrations table
create table public.registrations (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.users(id),
  event_id uuid references public.events(id),
  registered_at timestamp with time zone default now()
);

-- Enable RLS on registrations
alter table public.registrations enable row level security;
create policy "Users can view their own registrations." on public.registrations for select using (auth.uid() = user_id);
create policy "Admins can view all registrations." on public.registrations for select using (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);
create policy "Users can register themselves." on public.registrations for insert with check (auth.uid() = user_id);
create policy "Users can cancel their own registration." on public.registrations for delete using (auth.uid() = user_id);

-- Create attendance table
create table public.attendance (
  id uuid default gen_random_uuid() primary key,
  event_id uuid references public.events(id),
  user_id uuid references public.users(id),
  status text check (status in ('present', 'absent'))
);

-- Enable RLS on attendance
alter table public.attendance enable row level security;
create policy "Users can view their own attendance." on public.attendance for select using (auth.uid() = user_id);
create policy "Admins can view all attendance." on public.attendance for select using (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);
create policy "Admins can manage attendance." on public.attendance for all using (
  exists (select 1 from public.users where id = auth.uid() and role = 'admin')
);
