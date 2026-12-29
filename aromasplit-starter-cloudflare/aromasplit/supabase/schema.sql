-- Aromasplit production schema foundation (PostgreSQL / Supabase)
create extension if not exists pgcrypto;
create type public.product_kind as enum ('decant','full_bottle','discovery_set');
create type public.order_status as enum ('placed','confirmed','processing','shipped','out_for_delivery','delivered','cancelled');
create type public.payment_status as enum ('pending','paid','failed','refunded');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text, phone text, role text not null default 'customer' check (role in ('customer','admin')),
 created_at timestamptz not null default now()
);
create table public.brands (
 id uuid primary key default gen_random_uuid(), name text not null unique, slug text not null unique,
 description text, logo_url text, is_active boolean not null default true, created_at timestamptz not null default now()
);
create table public.products (
 id uuid primary key default gen_random_uuid(), brand_id uuid references public.brands(id),
 name text not null, slug text not null unique, description text, kind public.product_kind not null,
 concentration text, fragrance_family text, top_notes text[] default '{}', middle_notes text[] default '{}',
 base_notes text[] default '{}', occasion text[] default '{}', season text[] default '{}',
 image_url text, gallery_urls text[] default '{}', is_published boolean not null default false,
 is_featured boolean not null default false, is_best_seller boolean not null default false,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.variants (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id) on delete cascade,
 label text not null, volume_ml numeric(7,2), price_bdt integer not null check(price_bdt >= 0),
 compare_at_bdt integer, stock_qty integer not null default 0 check(stock_qty >= 0),
 is_enabled boolean not null default true, sku text unique, created_at timestamptz not null default now(),
 unique(product_id,label)
);
create table public.customers (
 id uuid primary key default gen_random_uuid(), full_name text not null, phone text not null,
 email text, created_at timestamptz not null default now()
);
create table public.orders (
 id uuid primary key default gen_random_uuid(), order_number text not null unique,
 customer_id uuid references public.customers(id), customer_name text not null, phone text not null,
 email text, district text not null, area text not null, address text not null, instructions text,
 subtotal_bdt integer not null, delivery_bdt integer not null, discount_bdt integer not null default 0,
 total_bdt integer not null, payment_method text not null default 'cod',
 payment_status public.payment_status not null default 'pending',
 status public.order_status not null default 'placed', courier_name text, tracking_ref text,
 created_at timestamptz not null default now()
);
create table public.order_items (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id),
 product_id uuid references public.products(id), variant_id uuid references public.variants(id),
 product_name text not null, brand_name text, variant_label text, unit_price_bdt integer not null,
 quantity integer not null check(quantity > 0), line_total_bdt integer not null
);
create table public.inventory_movements (
 id uuid primary key default gen_random_uuid(), variant_id uuid not null references public.variants(id),
 delta integer not null, reason text not null, order_id uuid references public.orders(id),
 actor_id uuid references auth.users(id), created_at timestamptz not null default now()
);
create index products_public_idx on public.products(is_published,kind);
create index products_brand_idx on public.products(brand_id);
create index variants_stock_idx on public.variants(product_id,is_enabled,stock_qty);
create index orders_phone_idx on public.orders(phone);
create index orders_created_idx on public.orders(created_at desc);

alter table public.profiles enable row level security;
alter table public.brands enable row level security;
alter table public.products enable row level security;
alter table public.variants enable row level security;
alter table public.customers enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.inventory_movements enable row level security;

create policy "Public can view active brands" on public.brands for select using (is_active = true);
create policy "Public can view published products" on public.products for select using (is_published = true);
create policy "Public can view enabled variants for published products" on public.variants for select using (is_enabled = true and exists(select 1 from public.products p where p.id=product_id and p.is_published=true));
-- Admin-only writes and private customer/order access must be implemented through
-- server routes using a service-role key after explicit profile role verification.
-- Never expose SUPABASE_SERVICE_ROLE_KEY to the browser.
