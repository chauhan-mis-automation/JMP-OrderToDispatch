# O2D FMS (Order-to-Dispatch / Inventory / Production)

React + Vite + Supabase.

## New client setup
1. **Supabase**: create a new project. Open *SQL Editor* and run, in this order:
   1. `supabase/1_schema.sql`  (tables, security, login functions, PO-documents storage bucket, first admin user)
   2. `supabase/2_master_data.sql`  (optional starter masters: items, sizes, thickness, stages, machines)
2. **Keys**: Project Settings -> API -> copy *Project URL* and the *anon public* key.
3. **Local run**: copy `.env.example` to `.env`, fill the two values, then `npm install` and `npm run dev`.
4. **Login**: username `admin`, password `Admin@123`. Change it right away from the Users page.
5. **Deploy (Netlify)**: push to a new GitHub repo, import it in Netlify
   (build command `npm run build`, publish directory `dist`) and add the same two variables
   (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`) under Site settings -> Environment variables.
   Never commit the `.env` file (it is already in `.gitignore`).
