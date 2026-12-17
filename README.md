# Kinatwe SACCO website

A responsive static homepage for Kinatwe SACCO.

## Website
- `index.html` — public-facing homepage.
- `.github/workflows/pages.yml` — GitHub Pages deployment workflow.

## Publish with GitHub Pages
1. Open this repository's **Settings → Pages**.
2. Under **Build and deployment**, choose **GitHub Actions** as the source.
3. Save. The workflow deploys on pushes to `main`; it can also be started manually from **Actions**.

## Launch requirements
The member portal shown on the homepage is a placeholder, not an active login system. Do not collect passwords, identity documents, member numbers, deposits or financial information on this static site. Before enabling member accounts, arrange a properly secured backend, database, authentication, access controls, backups and a privacy/security review.

Confirm the SACCO's official registration details, contact information, approved products, policies and leadership titles before publishing them as verified facts.

Repository visibility is public to support GitHub Pages hosting. Keep all private member information and credentials out of this repository.

## Secure backend preparation

- `supabase/schema.sql` is a **preparation scaffold only** for a future Supabase backend.
- Kinatwe SACCO is currently not registered. Do not use the scaffold to open member accounts, collect deposits, process payments or operate loans.
- The SQL intentionally enables row-level security and grants no table access to the browser's `anon` or `authenticated` roles. It defines no client access policies.
- Do not paste database passwords, Supabase service-role keys, API secrets or member information into this repository, website code, issues or chat.
- A Supabase project must be created separately. Before any live deployment, confirm legal registration and governance approvals, complete a privacy/security review, define least-privilege RLS policies, and implement server-side approval/audit workflows.
- The service-role key must remain server-side only; never put it in GitHub Pages or any public JavaScript.
