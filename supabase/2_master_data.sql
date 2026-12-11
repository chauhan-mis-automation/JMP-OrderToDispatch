-- =====================================================================
-- O2D FMS  -  NEW CLIENT SETUP  (2 of 2)  :  STARTER MASTER DATA
-- Run this AFTER 1_schema.sql.   (Optional but recommended)
-- Only generic setup data (item list, sizes, thickness, stages, machines...).
-- NO party / order / stock / user data of the old client is included.
-- Edit the lists below to suit the new client BEFORE running, or change
-- them later from the app's Master screens.
-- =====================================================================

insert into public.items (name) values
 ('BLOCKBOARD'),('FLUSH DOOR'),('MEMBRANE DOOR'),('PLYWOOD'),('PVC MEMBRANE DOOR'),('PVC VENEER DOOR'),('SUPER PVC')
on conflict do nothing;

insert into public.thickness (label) values
 ('4MM'),('6MM'),('9MM'),('12MM'),('15MM'),('16MM'),('18MM'),('19MM'),('25MM'),('30MM'),('35MM'),('40MM')
on conflict do nothing;

insert into public.sizes_ft (label)
select unnest(array['5x3','5x4','6x3','6x4','7x3','7x4','8x3','8x4','5x5','6x6'])
on conflict do nothing;
-- door sizes in inches: length x width
insert into public.sizes_ft (label)
select l || ' X ' || w
from unnest(array[69,70,71,72,75,78,79,80,81,82,84]) l,
     unnest(array[24,26,27,28,30,32,33,34,36,38,39,40,42]) w
on conflict do nothing;

insert into public.uom_master (name, sequence) values
 ('Kg',1),('Ltr',2),('Sheet',3),('Nos',4),('Mtr',5),('KWH',6),('Box',7),('Roll',8),('Ton',9),('Bag',10),('Pcs',11),('Pair',12),('COIL',13),('SET',14)
on conflict do nothing;

insert into public.section_master (name, sequence) values
 ('Production Floor',1),('Cutting',2),('Assembly',3),('Packing',4),('QC',5),('Maintenance',6),('Store',7)
on conflict do nothing;

insert into public.item_thickness_map (item_name, thickness, sequence) values
 ('BLOCKBOARD','19MM',1),('BLOCKBOARD','25MM',2),
 ('FLUSH DOOR','30MM',1),('FLUSH DOOR','35MM',2),
 ('MEMBRANE DOOR','19MM',1),('MEMBRANE DOOR','30MM',2),
 ('PLYWOOD','4MM',1),('PLYWOOD','6MM',2),('PLYWOOD','9MM',3),('PLYWOOD','12MM',4),('PLYWOOD','16MM',5),('PLYWOOD','19MM',6),
 ('PVC MEMBRANE DOOR','19MM',1),('PVC MEMBRANE DOOR','30MM',2),
 ('PVC VENEER DOOR','19MM',1),('PVC VENEER DOOR','30MM',2),
 ('SUPER PVC','30MM',1)
on conflict do nothing;

insert into public.item_size_map (item_name, size, sequence) values
 ('BLOCKBOARD','8x4',1),('BLOCKBOARD','7x4',2),('BLOCKBOARD','6x4',3),('BLOCKBOARD','5x4',4),('BLOCKBOARD','8x3',5),('BLOCKBOARD','7x3',6),('BLOCKBOARD','6x3',7),('BLOCKBOARD','5x3',8),
 ('PLYWOOD','8x4',1),('PLYWOOD','7x4',2),('PLYWOOD','6x4',3),('PLYWOOD','5x4',4),('PLYWOOD','8x3',5),('PLYWOOD','7x3',6),('PLYWOOD','6x3',7),('PLYWOOD','5x3',8),
 ('FLUSH DOOR','79x36',1),('FLUSH DOOR','79x30',2),('FLUSH DOOR','81x33',3),('FLUSH DOOR','81x36',4),('FLUSH DOOR','81X30',5),
 ('MEMBRANE DOOR','78x36',1),('MEMBRANE DOOR','78x30',2),('MEMBRANE DOOR','78X39',3),('MEMBRANE DOOR','78x33',4),('MEMBRANE DOOR','81x36',5),('MEMBRANE DOOR','79X42',6),
 ('PVC MEMBRANE DOOR','78x36',1),('PVC MEMBRANE DOOR','78x30',2),('PVC MEMBRANE DOOR','78X39',3),('PVC MEMBRANE DOOR','78x33',4),('PVC MEMBRANE DOOR','81x36',5),('PVC MEMBRANE DOOR','79X42',6),
 ('PVC VENEER DOOR','78x36',1),('PVC VENEER DOOR','78x30',2),('PVC VENEER DOOR','78X39',3),('PVC VENEER DOOR','78x33',4),('PVC VENEER DOOR','81x36',5),('PVC VENEER DOOR','79X42',6),
 ('SUPER PVC','78x36',1),('SUPER PVC','78x30',2),('SUPER PVC','78X39',3),('SUPER PVC','78x33',4),('SUPER PVC','81x36',5),('SUPER PVC','79X42',6)
on conflict do nothing;
-- make sure every size used above also exists in the size master
insert into public.sizes_ft (label) select distinct size from public.item_size_map on conflict do nothing;

-- door model numbers
insert into public.item_models (item_name, model_number)
select 'MEMBRANE DOOR', 'EMD-' || g from generate_series(51,85) g
on conflict do nothing;
insert into public.item_models (item_name, model_number)
select 'MEMBRANE DOOR', 'MD-' || lpad(g::text,3,'0') from generate_series(22,33) g
on conflict do nothing;
insert into public.item_models (item_name, model_number) values
 ('PVC VENEER DOOR','E3 - 2002'),('PVC VENEER DOOR','E3 - 2003'),('PVC VENEER DOOR','E3 - 2004'),('PVC VENEER DOOR','E3 - 4001'),('PVC VENEER DOOR','E3 - 4005'),('PVC VENEER DOOR','E3 - 4008'),
 ('SUPER PVC','EP - 3202'),('SUPER PVC','EP - 3203'),('SUPER PVC','EP - 3205'),('SUPER PVC','EP - 3206'),('SUPER PVC','EP - 3208'),('SUPER PVC','EP - 3209')
on conflict do nothing;

insert into public.production_lines (name) values
 ('Line 1 - Veneer & Press'),('Line 2 - Blockboard'),('Line 3 - Door Assembly')
on conflict do nothing;

insert into public.production_stages (name, sequence) values
 ('Veneer Peeling / Core Prep',1),('Glue Spreading',2),('Lay-up (Assembly)',3),('Hot Press',4),('Cutting & Trimming',5),('Sanding',6)
on conflict do nothing;

insert into public.stage_master (department, stage, sequence) values
 ('Door','Cutting',1),('Door','Component Preparation',2),('Door','Assembly',3),('Door','Pressing',4),('Door','Sanding',5),('Door','Routing / Grooving',6),('Door','Lamination / Veneer',7),('Door','Finishing / Painting',8),('Door','QC',9),
 ('Furniture','Cutting',1),('Furniture','Machining',2),('Furniture','Drilling',3),('Furniture','Grinding',4),('Furniture','Polishing',5),('Furniture','Plating / Coating',6),('Furniture','Assembly',7),('Furniture','QC / Packing',8),
 ('Plywood','Veneer Preparation',1),('Plywood','Drying',2),('Plywood','Glue / Assembly',3),('Plywood','Cold Press',4),('Plywood','Hot Press',5),('Plywood','Trimming',6),('Plywood','Sanding',7),('Plywood','QC / Grading',8)
on conflict do nothing;

insert into public.target_master (department, product, stage, capacity_8hr, daily_target, unit) values
 ('Plywood','PLYWOOD','Hot Press',400,380,'Sheets'),
 ('Plywood','PLYWOOD','Sanding',450,420,'Sheets'),
 ('Plywood','PLYWOOD','Veneer Preparation',500,470,'Sheets'),
 ('Plywood','PLYWOOD','Drying',333,300,'Sheets'),
 ('Plywood','PLYWOOD','Glue / Assembly',250,200,'Sheets'),
 ('Plywood','BLOCKBOARD','Hot Press',350,330,'Sheets'),
 ('Door','FLUSH DOOR','Assembly',100,90,'Nos'),
 ('Door','FLUSH DOOR','Finishing / Painting',110,95,'Nos'),
 ('Door','MEMBRANE DOOR','Assembly',90,80,'Nos')
on conflict do nothing;

insert into public.hot_press_params (param_key, label, input_type, sequence) values
 ('core_line_2','Core Line (2nd reading)','number',1),
 ('long_press_line_2','Long Press Line (2nd reading)','number',2),
 ('short_panel_line_2','Short Panel Line (2nd reading)','number',3)
on conflict do nothing;

-- Daily Sheet machines (more can be added from the app with the + button)
insert into public.production_machines (name, sequence) values ('Hot Press 1',1),('Hot Press 2',2)
on conflict do nothing;
