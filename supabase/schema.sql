create extension if not exists pgcrypto;
create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade, username text unique, display_name text, bio text default '', avatar_url text, role text not null default 'user' check(role in ('user','admin')), created_at timestamptz default now());
create table if not exists public.posts(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,body text not null check(char_length(body)<=2000),media_url text,visibility text not null default 'public' check(visibility in ('public','followers','private')),created_at timestamptz default now());
create table if not exists public.post_likes(post_id uuid references public.posts(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,created_at timestamptz default now(),primary key(post_id,user_id));
create table if not exists public.comments(id uuid primary key default gen_random_uuid(),post_id uuid references public.posts(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,body text not null check(char_length(body)<=1000),created_at timestamptz default now());
create table if not exists public.follows(follower_id uuid references public.profiles(id) on delete cascade,followed_id uuid references public.profiles(id) on delete cascade,created_at timestamptz default now(),primary key(follower_id,followed_id),check(follower_id<>followed_id));
create table if not exists public.stories(id uuid primary key default gen_random_uuid(),user_id uuid references public.profiles(id) on delete cascade,media_url text not null,expires_at timestamptz default now()+interval '24 hours',created_at timestamptz default now());
create table if not exists public.reels(id uuid primary key default gen_random_uuid(),user_id uuid references public.profiles(id) on delete cascade,video_url text not null,caption text default '',created_at timestamptz default now());
create table if not exists public.conversations(id uuid primary key default gen_random_uuid(),created_at timestamptz default now());
create table if not exists public.conversation_members(conversation_id uuid references public.conversations(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,primary key(conversation_id,user_id));
create table if not exists public.messages(id uuid primary key default gen_random_uuid(),conversation_id uuid references public.conversations(id) on delete cascade,sender_id uuid references public.profiles(id) on delete cascade,body text not null check(char_length(body)<=4000),created_at timestamptz default now());
create table if not exists public.notifications(id uuid primary key default gen_random_uuid(),recipient_id uuid references public.profiles(id) on delete cascade,actor_id uuid references public.profiles(id) on delete set null,kind text not null,entity_id uuid,read_at timestamptz,created_at timestamptz default now());
create table if not exists public.subscriptions(id uuid primary key default gen_random_uuid(),user_id uuid references public.profiles(id) on delete cascade,plan text check(plan in ('premium_monthly','advertiser_weekly')),status text default 'pending' check(status in ('pending','active','expired','cancelled','failed')),amount_kobo integer not null,paystack_reference text unique,starts_at timestamptz,ends_at timestamptz,created_at timestamptz default now());
create table if not exists public.reports(id uuid primary key default gen_random_uuid(),reporter_id uuid references public.profiles(id) on delete cascade,target_type text not null,target_id uuid not null,reason text not null,status text default 'open',created_at timestamptz default now());
create table if not exists public.ad_campaigns(id uuid primary key default gen_random_uuid(),advertiser_id uuid references public.profiles(id) on delete cascade,title text not null,creative_url text,destination_url text,status text default 'pending',starts_at timestamptz,ends_at timestamptz,created_at timestamptz default now());

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name',split_part(new.email,'@',1))); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security; alter table public.posts enable row level security; alter table public.post_likes enable row level security; alter table public.comments enable row level security; alter table public.follows enable row level security; alter table public.stories enable row level security; alter table public.reels enable row level security; alter table public.conversations enable row level security; alter table public.conversation_members enable row level security; alter table public.messages enable row level security; alter table public.notifications enable row level security; alter table public.subscriptions enable row level security; alter table public.reports enable row level security; alter table public.ad_campaigns enable row level security;

create policy "profiles read" on public.profiles for select to authenticated using(true);
create policy "own profile update" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy "public or own posts read" on public.posts for select to authenticated using(visibility='public' or user_id=auth.uid());
create policy "own posts insert" on public.posts for insert to authenticated with check(user_id=auth.uid());
create policy "own posts update" on public.posts for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own posts delete" on public.posts for delete to authenticated using(user_id=auth.uid());
create policy "likes read" on public.post_likes for select to authenticated using(true);
create policy "like as self" on public.post_likes for insert to authenticated with check(user_id=auth.uid());
create policy "unlike as self" on public.post_likes for delete to authenticated using(user_id=auth.uid());
create policy "comments read" on public.comments for select to authenticated using(true);
create policy "comment as self" on public.comments for insert to authenticated with check(user_id=auth.uid());
create policy "follow read" on public.follows for select to authenticated using(true);
create policy "follow as self" on public.follows for insert to authenticated with check(follower_id=auth.uid());
create policy "unfollow self" on public.follows for delete to authenticated using(follower_id=auth.uid());
create policy "stories current read" on public.stories for select to authenticated using(expires_at>now());
create policy "story own insert" on public.stories for insert to authenticated with check(user_id=auth.uid());
create policy "reels read" on public.reels for select to authenticated using(true);
create policy "reel own insert" on public.reels for insert to authenticated with check(user_id=auth.uid());
create policy "member read messages" on public.messages for select to authenticated using(exists(select 1 from public.conversation_members cm where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid()));
create policy "member send own message" on public.messages for insert to authenticated with check(sender_id=auth.uid() and exists(select 1 from public.conversation_members cm where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid()));
create policy "own notifications read" on public.notifications for select to authenticated using(recipient_id=auth.uid());
create policy "own subscriptions read" on public.subscriptions for select to authenticated using(user_id=auth.uid());
create policy "report insert" on public.reports for insert to authenticated with check(reporter_id=auth.uid());
create policy "own reports read" on public.reports for select to authenticated using(reporter_id=auth.uid());
create policy "own ad read" on public.ad_campaigns for select to authenticated using(advertiser_id=auth.uid());
create policy "own ad create" on public.ad_campaigns for insert to authenticated with check(advertiser_id=auth.uid());
-- IMPORTANT: subscription updates, admin moderation, and ad approval must be server-only.
