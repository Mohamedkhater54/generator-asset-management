# Generator Asset Management

React + Vite + Supabase application for generator profiles and QR-only asset stickers.

## 1. Configure Supabase

- Use your existing `public.generators` table with the 15 columns from the setup conversation.
- Run `supabase/setup.sql` in Supabase SQL Editor. It creates private membership policies.
- In Supabase **Authentication > Users**, create an account for yourself (or invite a user and have them set a password). Copy that user's UUID.
- Run the following in SQL Editor, replacing the placeholder with your actual Auth UUID:

```sql
insert into public.app_members(user_id,role)
values ('YOUR_AUTH_USER_UUID','admin')
on conflict (user_id) do update set role=excluded.role;
```

- Add technicians as Supabase Auth users and insert their UUIDs into `app_members` with role `technician`. They can view records but cannot edit them.
- Do not disable RLS or use a secret/service-role key in browser code.

## 2. Configure environment

Copy `.env.example` to `.env` and replace placeholders. Never commit `.env`.

- `VITE_SUPABASE_URL`: Supabase Project URL.
- `VITE_SUPABASE_PUBLISHABLE_KEY`: Supabase publishable key (`sb_publishable_...`).
- `VITE_PUBLIC_BASE_URL`: Your permanent Vercel domain, e.g. `https://your-app.vercel.app` (no trailing slash). This must be finalized **before printing stickers**.

## 3. Run locally

Requires Node.js 20+.

```bash
npm install
npm run dev
```

## 4. Deploy

1. Upload all project files (not `.env`) to your private GitHub repository root.
2. In Vercel import the repository as a Vite project. Build command: `npm run build`; output directory: `dist`.
3. Set the three `VITE_...` environment variables in Vercel project settings.
4. Deploy and verify the permanent domain. Redeploy if you change environment variables.
5. Log in with the Supabase Auth user created in step 1.
6. Create a generator, save it, open its profile, download a QR sticker, and scan it with a separate phone. The profile should open without signing in.

## Important

- The application uses **public profiles**, requiring no login. QR stickers contain only a link and Asset ID, not technical specifications.
- **Do not print stickers before your domain is permanent and the cross-device test succeeds.** Changing the domain will invalidate already-printed QR URLs.
- No in-app camera scanner is included: use a smartphone's built-in QR scanner, or paste the scanned URL in the Scan / find QR screen.
- The UI currently allows any authenticated member to see edit buttons, but database policies restrict writes to admins. A later iteration can hide controls based on role.
- This starter does not include structured maintenance history, audit logs, bulk import, backups, or production monitoring.
- Vercel Hobby plan terms may restrict company/commercial use. Choose an appropriate hosting plan for operational use.

## Public profile access

Run `supabase/public_read.sql` in Supabase SQL Editor (if you have not already enabled public SELECT). This makes **every column** of the `generators` table publicly readable, including location, serial numbers and maintenance notes. Administrator write policies remain separate. Public visitors open `https://YOUR-DOMAIN/?asset=GEN-0001` without login. Use the **Admin sign in** button to manage records.
