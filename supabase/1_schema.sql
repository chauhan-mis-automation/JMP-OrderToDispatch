-- =====================================================================
-- O2D FMS  -  NEW CLIENT SETUP  (1 of 2)  :  DATABASE STRUCTURE
-- Run this FIRST in Supabase Dashboard -> SQL Editor -> New query -> Run.
-- It creates only EMPTY tables (no data of the old client).
-- Safe to run on a fresh Supabase project. Run it only once.
-- =====================================================================

-- ---------- extensions (password hashing for login) ----------
create extension if not exists pgcrypto with schema extensions;

-- ---------- tables ----------
create table public.users (
  id uuid not null default gen_random_uuid(),
  username text not null,
  password_hash text not null,
  name text not null,
  roles text[] not null default '{}'::text[],
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint users_pkey primary key (id),
  constraint users_username_key unique (username)
);

-- masters
create table public.brands (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint brands_pkey primary key (id), constraint brands_name_key unique (name));
create table public.destinations (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint destinations_pkey primary key (id), constraint destinations_name_key unique (name));
create table public.parties (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint parties_pkey primary key (id), constraint parties_name_key unique (name));
create table public.sales_persons (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint sales_persons_pkey primary key (id), constraint sales_persons_name_key unique (name));
create table public.party_sales_links (
  id uuid not null default gen_random_uuid(), party_name text not null, sales_person text not null,
  constraint party_sales_links_pkey primary key (id),
  constraint party_sales_links_party_name_sales_person_key unique (party_name, sales_person));
create table public.items (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint items_pkey primary key (id), constraint items_name_key unique (name));
create table public.sizes_ft (
  id uuid not null default gen_random_uuid(), label text not null, created_at timestamptz not null default now(),
  constraint sizes_ft_pkey primary key (id), constraint sizes_ft_label_key unique (label));
create table public.thickness (
  id uuid not null default gen_random_uuid(), label text not null, created_at timestamptz not null default now(),
  constraint thickness_pkey primary key (id), constraint thickness_label_key unique (label));
create table public.item_models (
  id uuid not null default gen_random_uuid(), item_name text not null, model_number text not null, created_at timestamptz not null default now(),
  constraint item_models_pkey primary key (id), constraint item_models_item_name_model_number_key unique (item_name, model_number));
create table public.item_size_map (
  id uuid not null default gen_random_uuid(), item_name text not null, size text not null, sequence integer not null default 0, created_at timestamptz not null default now(),
  constraint item_size_map_pkey primary key (id), constraint item_size_map_item_name_size_key unique (item_name, size));
create table public.item_thickness_map (
  id uuid not null default gen_random_uuid(), item_name text not null, thickness text not null, sequence integer not null default 0, created_at timestamptz not null default now(),
  constraint item_thickness_map_pkey primary key (id), constraint item_thickness_map_item_name_thickness_key unique (item_name, thickness));
create table public.uom_master (
  id uuid not null default gen_random_uuid(), name text not null, sequence integer not null default 0, created_at timestamptz not null default now(),
  constraint uom_master_pkey primary key (id), constraint uom_master_name_key unique (name));
create table public.section_master (
  id uuid not null default gen_random_uuid(), name text not null, sequence integer not null default 0, created_at timestamptz not null default now(),
  constraint section_master_pkey primary key (id), constraint section_master_name_key unique (name));
create table public.stage_master (
  id uuid not null default gen_random_uuid(), department text not null, stage text not null, sequence integer not null, created_at timestamptz not null default now(),
  constraint stage_master_pkey primary key (id), constraint stage_master_department_stage_key unique (department, stage));
create table public.target_master (
  id uuid not null default gen_random_uuid(), department text not null, product text not null, stage text not null,
  capacity_8hr numeric not null default 0, daily_target numeric not null default 0, unit text not null default ''::text,
  created_at timestamptz not null default now(),
  constraint target_master_pkey primary key (id), constraint target_master_department_product_stage_key unique (department, product, stage));
create table public.hot_press_params (
  id uuid not null default gen_random_uuid(), param_key text not null, label text not null, input_type text not null default 'number'::text,
  sequence integer not null default 0, created_at timestamptz not null default now(),
  constraint hot_press_params_pkey primary key (id), constraint hot_press_params_param_key_key unique (param_key));

-- orders / dispatch
create table public.orders (
  id uuid not null default gen_random_uuid(),
  order_id text not null,
  order_date date not null,
  party_name text not null,
  sales_person text,
  brand text,
  destination text not null,
  file_link text,
  remark text,
  total_qty numeric not null default 0,
  original_qty numeric,
  total_weight numeric not null default 0,
  status text not null default 'Pending'::text,
  created_by text,
  approved_by text,
  approved_at timestamptz,
  plan_dispatch_date date,
  truck_no text,
  bill_amount numeric,
  created_at timestamptz not null default now(),
  dispatched_at timestamptz,
  address text,
  bill_no text,
  transport text,
  client_order_no text,
  indent_date date,
  driver_name text,
  driver_mobile text,
  mode_of_vehicle text,
  closed_manually boolean not null default false,
  close_remark text,
  closed_by text,
  constraint orders_pkey primary key (id),
  constraint orders_order_id_key unique (order_id)
);
create table public.order_items (
  id uuid not null default gen_random_uuid(),
  order_id text not null,
  item_name text not null,
  brand text, size text, size_mtr text, thickness text,
  qty numeric not null default 0,
  na numeric not null default 0,
  weight_ton numeric not null default 0,
  shade text, model text, remark text,
  created_at timestamptz not null default now(),
  constraint order_items_pkey primary key (id),
  constraint order_items_order_id_fkey foreign key (order_id) references public.orders(order_id) on delete cascade
);
create table public.dispatch_logs (
  id uuid not null default gen_random_uuid(),
  order_id text not null,
  dispatched_by text,
  item_name text not null,
  brand text, size text, thickness text,
  ordered_qty numeric not null default 0,
  dispatched_qty numeric not null default 0,
  pending_qty numeric not null default 0,
  variance_status text not null default 'Full'::text,
  created_at timestamptz not null default now(),
  truck_no text,
  bill_amount numeric,
  constraint dispatch_logs_pkey primary key (id),
  constraint dispatch_logs_order_id_fkey foreign key (order_id) references public.orders(order_id) on delete cascade
);
create table public.order_edit_history (
  id uuid not null default gen_random_uuid(),
  order_id text not null,
  edited_by text,
  edited_at timestamptz not null default now(),
  before_order jsonb, before_items jsonb, after_order jsonb, after_items jsonb,
  constraint order_edit_history_pkey primary key (id)
);

-- inventory
create table public.raw_materials (
  id uuid not null default gen_random_uuid(),
  name text not null,
  unit text not null,
  created_at timestamptz not null default now(),
  item_code text,
  category text not null default 'Raw Material'::text,
  section text,
  constraint raw_materials_pkey primary key (id),
  constraint raw_materials_item_code_key unique (item_code),
  constraint raw_materials_name_key unique (name),
  constraint raw_materials_category_check check (category = any (array['Raw Material'::text,'Consumable'::text,'Packing Material'::text,'Utility'::text]))
);
create table public.rm_stock (
  id uuid not null default gen_random_uuid(),
  material_id uuid not null,
  qty_available numeric not null default 0,
  updated_at timestamptz not null default now(),
  min_stock numeric not null default 0,
  max_stock numeric not null default 0,
  location text not null default ''::text,
  remarks text not null default ''::text,
  opening_qty numeric not null default 0,
  constraint rm_stock_pkey primary key (id),
  constraint rm_stock_material_id_key unique (material_id),
  constraint rm_stock_material_id_fkey foreign key (material_id) references public.raw_materials(id) on delete cascade
);
create table public.material_issues (
  id uuid not null default gen_random_uuid(),
  material_id uuid not null,
  qty_issued numeric not null default 0,
  issued_to text not null default ''::text,
  issue_date date not null default current_date,
  remarks text not null default ''::text,
  issued_by text,
  created_at timestamptz not null default now(),
  qty_before numeric not null default 0,
  qty_after numeric not null default 0,
  section text,
  constraint material_issues_pkey primary key (id),
  constraint material_issues_material_id_fkey foreign key (material_id) references public.raw_materials(id)
);
create table public.fg_items (
  id uuid not null default gen_random_uuid(),
  fg_id text not null,
  fg_name text not null,
  item_name text not null,
  brand text not null default ''::text,
  size text not null,
  thickness text not null,
  created_at timestamptz not null default now(),
  constraint fg_items_pkey primary key (id),
  constraint fg_items_fg_id_key unique (fg_id)
);
create table public.fg_stock (
  id uuid not null default gen_random_uuid(),
  item_name text not null,
  brand text not null default ''::text,
  size text not null,
  thickness text not null,
  qty_available numeric not null default 0,
  updated_at timestamptz not null default now(),
  fg_id text,
  min_stock numeric not null default 0,
  max_stock numeric not null default 0,
  location text not null default ''::text,
  remarks text not null default ''::text,
  constraint fg_stock_pkey primary key (id),
  constraint fg_stock_item_name_brand_size_thickness_key unique (item_name, brand, size, thickness),
  constraint fg_stock_fg_id_fkey foreign key (fg_id) references public.fg_items(fg_id)
);
create table public.item_bom (
  id uuid not null default gen_random_uuid(),
  item_name text not null,
  thickness text not null,
  material_id uuid not null,
  basis text not null,
  qty_per_unit numeric not null default 0,
  created_at timestamptz not null default now(),
  bom_id text,
  constraint item_bom_pkey primary key (id),
  constraint item_bom_item_name_thickness_material_id_key unique (item_name, thickness, material_id),
  constraint item_bom_basis_check check (basis = any (array['per_sqmtr'::text,'per_piece'::text])),
  constraint item_bom_material_id_fkey foreign key (material_id) references public.raw_materials(id) on delete cascade
);

-- purchase orders
create table public.purchase_orders (
  id uuid not null default gen_random_uuid(),
  po_number text not null,
  vendor_name text not null,
  status text not null default 'Ordered'::text,
  created_at timestamptz not null default now(),
  vendor_address text not null default ''::text,
  delivery_location text not null default ''::text,
  expected_date date,
  payment_terms text not null default ''::text,
  remarks text not null default ''::text,
  created_by text,
  po_date date,
  file_url text,
  file_name text,
  materials_remarks text,
  constraint purchase_orders_pkey primary key (id),
  constraint purchase_orders_po_number_key unique (po_number),
  constraint purchase_orders_status_check check (status = any (array['Ordered'::text,'Partially Received'::text,'Received'::text,'Closed Short'::text]))
);
create table public.purchase_order_items (
  id uuid not null default gen_random_uuid(),
  po_id uuid not null,
  material_id uuid not null,
  qty_ordered numeric not null default 0,
  rate numeric not null default 0,
  amount numeric not null default 0,
  qty_received numeric not null default 0,
  last_received_at timestamptz,
  created_at timestamptz not null default now(),
  qty_cancelled numeric not null default 0,
  constraint purchase_order_items_pkey primary key (id),
  constraint purchase_order_items_material_id_fkey foreign key (material_id) references public.raw_materials(id),
  constraint purchase_order_items_po_id_fkey foreign key (po_id) references public.purchase_orders(id) on delete cascade
);
create table public.po_receipt_logs (
  id uuid not null default gen_random_uuid(),
  po_id uuid not null,
  item_id uuid not null,
  material_id uuid,
  qty_received numeric not null default 0,
  received_at timestamptz not null default now(),
  received_by text,
  constraint po_receipt_logs_pkey primary key (id),
  constraint po_receipt_logs_item_id_fkey foreign key (item_id) references public.purchase_order_items(id) on delete cascade,
  constraint po_receipt_logs_material_id_fkey foreign key (material_id) references public.raw_materials(id),
  constraint po_receipt_logs_po_id_fkey foreign key (po_id) references public.purchase_orders(id) on delete cascade
);

-- production
create table public.production_lines (
  id uuid not null default gen_random_uuid(), name text not null, created_at timestamptz not null default now(),
  constraint production_lines_pkey primary key (id), constraint production_lines_name_key unique (name));
create table public.production_stages (
  id uuid not null default gen_random_uuid(), name text not null, sequence integer not null, created_at timestamptz not null default now(),
  constraint production_stages_pkey primary key (id), constraint production_stages_name_key unique (name));
create table public.production_jobs (
  id uuid not null default gen_random_uuid(),
  job_number text not null,
  order_id text not null,
  status text not null default 'Pending Material'::text,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  priority text not null default 'Medium'::text,
  line_id uuid,
  shift text,
  planned_start_date date,
  planned_end_date date,
  scheduled_by text,
  scheduled_at timestamptz,
  constraint production_jobs_pkey primary key (id),
  constraint production_jobs_job_number_key unique (job_number),
  constraint production_jobs_priority_check check (priority = any (array['Low'::text,'Medium'::text,'High'::text,'Urgent'::text])),
  constraint production_jobs_line_id_fkey foreign key (line_id) references public.production_lines(id),
  constraint production_jobs_order_id_fkey foreign key (order_id) references public.orders(order_id) on delete cascade
);
create table public.production_job_items (
  id uuid not null default gen_random_uuid(),
  job_id uuid not null,
  item_name text not null,
  brand text not null default ''::text,
  size text not null,
  thickness text not null,
  qty numeric not null default 0,
  constraint production_job_items_pkey primary key (id),
  constraint production_job_items_job_id_fkey foreign key (job_id) references public.production_jobs(id) on delete cascade
);
create table public.production_job_stages (
  id uuid not null default gen_random_uuid(),
  job_id uuid not null,
  stage_name text not null,
  sequence integer not null,
  status text not null default 'Pending'::text,
  started_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint production_job_stages_pkey primary key (id),
  constraint production_job_stages_job_id_fkey foreign key (job_id) references public.production_jobs(id) on delete cascade
);
create table public.qc_checks (
  id uuid not null default gen_random_uuid(),
  job_id uuid not null,
  total_qty numeric not null default 0,
  passed_qty numeric not null default 0,
  rejected_qty numeric not null default 0,
  remarks text,
  checked_by text,
  checked_at timestamptz not null default now(),
  item_name text,
  brand text default ''::text,
  size text,
  thickness text,
  constraint qc_checks_pkey primary key (id),
  constraint qc_checks_job_id_fkey foreign key (job_id) references public.production_jobs(id) on delete cascade
);
create table public.production_entries (
  id uuid not null default gen_random_uuid(),
  entry_date date not null default current_date,
  item_name text not null,
  brand text not null default ''::text,
  size text not null,
  thickness text not null,
  qty_produced numeric not null default 0,
  shift text not null default ''::text,
  remarks text not null default ''::text,
  created_by text,
  created_at timestamptz not null default now(),
  constraint production_entries_pkey primary key (id)
);
create table public.production_log (
  id uuid not null default gen_random_uuid(),
  entry_date date not null default current_date,
  shift text not null default ''::text,
  department text not null,
  product text not null,
  stage text not null,
  actual_qty numeric not null default 0,
  rejection_qty numeric not null default 0,
  remarks text not null default ''::text,
  created_by text,
  created_at timestamptz not null default now(),
  constraint production_log_pkey primary key (id)
);
create table public.hot_press_logs (
  id uuid not null default gen_random_uuid(),
  log_date date not null default current_date,
  shift text,
  load_no integer not null,
  size text, thickness text,
  pos numeric, ply_line numeric, glue_line numeric, core_line numeric, long_press_line numeric,
  short_panel_line numeric, face numeric, u_tion numeric, pressure numeric, temp numeric,
  remarks text, created_by text,
  created_at timestamptz not null default now(),
  extra_values jsonb not null default '{}'::jsonb,
  constraint hot_press_logs_pkey primary key (id)
);

-- Daily production sheet
create table public.production_machines (
  id uuid not null default gen_random_uuid(),
  name text not null,
  sequence integer not null default 0,
  created_by text,
  created_at timestamptz not null default now(),
  constraint production_machines_pkey primary key (id),
  constraint production_machines_name_key unique (name)
);
create table public.daily_production (
  id uuid not null default gen_random_uuid(),
  entry_date date not null,
  shift text not null,
  product text not null,
  thickness numeric not null,
  size text not null,
  prod_type text not null,
  pcs numeric not null default 0,
  created_by text,
  created_at timestamptz not null default now(),
  machine text not null default 'Hot Press 1'::text,
  constraint daily_production_pkey primary key (id),
  constraint daily_production_unique_entry unique (entry_date, shift, machine, product, thickness, size, prod_type)
);
create table public.production_custom_sizes (
  id uuid not null default gen_random_uuid(),
  product text not null, thickness numeric not null, size text not null, l numeric not null, w numeric not null,
  created_by text, created_at timestamptz not null default now(),
  constraint production_custom_sizes_pkey primary key (id),
  constraint production_custom_sizes_product_thickness_size_key unique (product, thickness, size)
);
create table public.production_hidden_sizes (
  id uuid not null default gen_random_uuid(),
  product text not null, thickness numeric not null, size text not null,
  created_by text, created_at timestamptz default now(),
  constraint production_hidden_sizes_pkey primary key (id),
  constraint production_hidden_sizes_product_thickness_size_key unique (product, thickness, size)
);

-- ---------- indexes ----------
create index idx_item_models_item_name on public.item_models (item_name);
create index idx_dispatch_logs_order_id on public.dispatch_logs (order_id);
create index idx_order_items_order_id on public.order_items (order_id);
create index idx_item_bom_item_thickness on public.item_bom (item_name, thickness);
create index idx_production_job_items_job on public.production_job_items (job_id);
create index idx_production_jobs_order on public.production_jobs (order_id);
create index idx_pjs_job on public.production_job_stages (job_id);
create index idx_production_entries_date on public.production_entries (entry_date);
create index idx_qc_job on public.qc_checks (job_id);
create index idx_po_items_po on public.purchase_order_items (po_id);
create index idx_po_items_material on public.purchase_order_items (material_id);
create index idx_production_log_date on public.production_log (entry_date);
create index idx_production_log_dept on public.production_log (department);
create index idx_order_edit_history_order on public.order_edit_history (order_id);
create index idx_orders_status on public.orders (status);
create index idx_orders_party on public.orders (party_name);
create index idx_orders_date on public.orders (order_date);
create index idx_material_issues_material on public.material_issues (material_id);
create index idx_material_issues_date on public.material_issues (issue_date);
create index idx_hot_press_logs_date on public.hot_press_logs (log_date);
create index po_receipt_logs_po_id_idx on public.po_receipt_logs (po_id);
create index po_receipt_logs_item_id_idx on public.po_receipt_logs (item_id);
create index daily_production_date_idx on public.daily_production (entry_date);

-- ---------- security (same open policies the app uses; the app does its own login) ----------
-- users table: NO direct access from the browser. Login/user admin happen only through the functions below.
alter table public.users enable row level security;

-- read + add only
do $$
declare t text;
begin
  foreach t in array array['parties','sales_persons','brands','items','sizes_ft','thickness','destinations','item_models',
    'party_sales_links','dispatch_logs','order_edit_history','item_size_map','item_thickness_map','section_master','uom_master'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy %I on public.%I for select to public using (true)', t||'_select_all', t);
    execute format('create policy %I on public.%I for insert to public with check (true)', t||'_insert_all', t);
  end loop;
  -- item maps also need delete
  create policy item_size_map_delete_all on public.item_size_map for delete to public using (true);
  create policy item_thickness_map_delete_all on public.item_thickness_map for delete to public using (true);
  -- orders: select/insert/update
  alter table public.orders enable row level security;
  create policy orders_select_all on public.orders for select to public using (true);
  create policy orders_insert_all on public.orders for insert to public with check (true);
  create policy orders_update_all on public.orders for update to public using (true);
  -- order_items: all four
  alter table public.order_items enable row level security;
  create policy order_items_select_all on public.order_items for select to public using (true);
  create policy order_items_insert_all on public.order_items for insert to public with check (true);
  create policy order_items_update_all on public.order_items for update to public using (true);
  create policy order_items_delete_all on public.order_items for delete to public using (true);
end $$;

-- full access
do $$
declare t text;
begin
  foreach t in array array['raw_materials','item_bom','fg_stock','rm_stock','fg_items','purchase_orders','production_jobs',
    'production_job_items','production_lines','production_stages','production_job_stages','qc_checks','production_entries',
    'target_master','production_log','stage_master','material_issues','hot_press_logs','daily_production','production_custom_sizes',
    'purchase_order_items','hot_press_params','po_receipt_logs','production_hidden_sizes','production_machines'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy %I on public.%I for select to public using (true)', t||'_select_all', t);
    execute format('create policy %I on public.%I for insert to public with check (true)', t||'_insert_all', t);
    execute format('create policy %I on public.%I for update to public using (true)', t||'_update_all', t);
    execute format('create policy %I on public.%I for delete to public using (true)', t||'_delete_all', t);
  end loop;
end $$;

-- ---------- login / user-management functions ----------
create or replace function public.login_user(p_username text, p_password text)
returns table(id uuid, username text, name text, roles text[])
language plpgsql security definer set search_path to 'public','extensions' as $$
begin
  return query
  select u.id, u.username, u.name, u.roles
  from public.users u
  where u.username = p_username and u.is_active = true
    and u.password_hash = extensions.crypt(p_password, u.password_hash);
end;
$$;

create or replace function public.admin_create_user(p_username text, p_password text, p_name text, p_roles text[])
returns table(id uuid, username text, name text, roles text[])
language plpgsql security definer set search_path to 'public','extensions' as $$
declare v_id uuid;
begin
  if exists (select 1 from public.users u where u.username = p_username) then
    raise exception 'Username already exists';
  end if;
  insert into public.users (username, password_hash, name, roles)
  values (p_username, extensions.crypt(p_password, extensions.gen_salt('bf')), p_name, p_roles)
  returning users.id into v_id;
  return query select u.id, u.username, u.name, u.roles from public.users u where u.id = v_id;
end;
$$;

create or replace function public.admin_list_users()
returns table(id uuid, username text, name text, roles text[], is_active boolean, created_at timestamptz)
language sql security definer set search_path to 'public' as $$
  select id, username, name, roles, is_active, created_at from public.users order by created_at asc;
$$;

create or replace function public.admin_update_user(p_id uuid, p_name text, p_roles text[], p_is_active boolean, p_new_password text default null)
returns void
language plpgsql security definer set search_path to 'public','extensions' as $$
begin
  if p_new_password is not null and length(p_new_password) > 0 then
    update public.users set name = p_name, roles = p_roles, is_active = p_is_active,
      password_hash = extensions.crypt(p_new_password, extensions.gen_salt('bf')) where id = p_id;
  else
    update public.users set name = p_name, roles = p_roles, is_active = p_is_active where id = p_id;
  end if;
end;
$$;

-- ---------- storage: bucket for PO attachments ----------
insert into storage.buckets (id, name, public) values ('po-documents', 'po-documents', true)
on conflict (id) do nothing;
create policy po_documents_public_read on storage.objects for select to public using (bucket_id = 'po-documents');
create policy po_documents_public_insert on storage.objects for insert to public with check (bucket_id = 'po-documents');

-- ---------- first login (CHANGE THE PASSWORD after your first login: Users page) ----------
insert into public.users (username, password_hash, name, roles)
values ('admin', extensions.crypt('Admin@123', extensions.gen_salt('bf')), 'Administrator', array['Admin']);
