-- Skema Database Supabase untuk Lexpoll News
-- Tabel: public.lexpoll_articles & Storage Bucket: article-images

create table if not exists public.lexpoll_articles (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique not null,
  excerpt text,
  content text not null,
  category text not null default 'Nasional',
  category_slug text not null default 'nasional',
  author text not null default 'Redaksi Lexpoll News',
  image_url text,
  user_id uuid references auth.users(id) default auth.uid(),
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_lexpoll_articles_created_at on public.lexpoll_articles(created_at desc);
create index if not exists idx_lexpoll_articles_category_slug on public.lexpoll_articles(category_slug);
create index if not exists idx_lexpoll_articles_user_id on public.lexpoll_articles(user_id);

alter table public.lexpoll_articles enable row level security;

grant select on public.lexpoll_articles to anon, authenticated;
grant insert, update, delete on public.lexpoll_articles to authenticated;

create policy "Public can read published lexpoll articles"
  on public.lexpoll_articles
  for select
  to anon, authenticated
  using (published = true);

create policy "Authenticated users can read own lexpoll articles"
  on public.lexpoll_articles
  for select
  to authenticated
  using ((select auth.uid()) = user_id or user_id is null);

create policy "Authenticated users can insert own lexpoll articles"
  on public.lexpoll_articles
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Authenticated users can update lexpoll articles"
  on public.lexpoll_articles
  for update
  to authenticated
  using ((select auth.uid()) = user_id or user_id is null)
  with check ((select auth.uid()) = user_id or user_id is null);

create policy "Authenticated users can delete lexpoll articles"
  on public.lexpoll_articles
  for delete
  to authenticated
  using ((select auth.uid()) = user_id or user_id is null);

-- Bucket Storage untuk upload gambar berita
insert into storage.buckets (id, name, public)
values ('article-images', 'article-images', true)
on conflict (id) do nothing;

-- Tabel Kategori Berita
create table if not exists public.lexpoll_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.lexpoll_categories enable row level security;

grant select on public.lexpoll_categories to anon, authenticated;
grant insert, update, delete on public.lexpoll_categories to authenticated;

create policy "Public can read lexpoll categories"
  on public.lexpoll_categories
  for select
  to anon, authenticated
  using (true);

insert into public.lexpoll_categories (name, slug, sort_order)
values
  ('Nasional', 'nasional', 1),
  ('Politik', 'politik', 2),
  ('Opini', 'opini', 3),
  ('Hukum', 'hukum', 4),
  ('HAM', 'ham', 5),
  ('Kebijakan Publik', 'kebijakan-publik', 6),
  ('Ekonomi', 'ekonomi', 7),
  ('Teknologi', 'teknologi', 8),
  ('Olahraga', 'olahraga', 9),
  ('Internasional', 'internasional', 10),
  ('Lifestyle', 'lifestyle', 11)
on conflict (slug) do update set
  name = excluded.name,
  sort_order = excluded.sort_order;
