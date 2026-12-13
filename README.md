# CreatorHub

CreatorHub is a mobile-first social platform for creators, posts, media, stories, communities, and private conversations.

**Live site:** https://kketydd-alt.github.io/CreatorHub/  
**Repository:** https://github.com/kketydd-alt/CreatorHub

## Current implementation

The site is a single-page frontend hosted on GitHub Pages. It connects directly to the CreatorHub Supabase project for authentication, database operations, and media storage.

Implemented frontend flows include:
- Sign-up, sign-in, password recovery, and sign-out through Supabase Auth.
- Public feed, creator profiles, follows, likes, comments, and post reports.
- Image and video attachments on posts.
- Image stories with a 24-hour expiry.
- Public communities and membership actions.
- Private one-to-one conversations and realtime message updates.
- Notifications and read-state updates.
- Per-user theme and language preferences.
- Responsive navigation, mobile layouts, PWA manifest, and service worker.

The frontend is not evidence that every production workflow has been end-to-end tested. Actual access depends on the deployed Supabase schema, RLS policies, Storage policies, Auth configuration, and provider availability.

## Architecture

- **Hosting:** GitHub Pages.
- **Frontend:** single-file HTML/CSS/JavaScript (index.html).
- **Backend:** Supabase Auth, Postgres, Storage, and Realtime.
- **PWA:** manifest.webmanifest, sw.js, and brand.svg.
- **Automated checks:** GitHub Actions validates inline JavaScript syntax, service worker syntax, manifest JSON, required page elements, unique IDs, and absence of service-role credentials in frontend code.

## Supabase configuration

The browser uses a Supabase **publishable** key. This key is designed to be public; it is not an administrative secret. Never place a Supabase secret key, legacy service-role key, database password, or other privileged credential in index.html.

The current database has Row Level Security enabled on the public application tables. Policies scope profile changes, posts, comments, follows, likes, community membership, messages, notifications, reports, and settings to the relevant account or conversation membership.

The Storage buckets used by the frontend are:
- avatars: public image delivery; uploads are limited by Storage policy to the owner's folder.
- post-media: public media delivery; uploads are limited by Storage policy to the owner's folder. Supported types are JPEG, PNG, WebP, MP4, and WebM.

Because these buckets are public, uploaded files may be viewed by anyone who has their public URL. Do not upload private or sensitive material.

### Security follow-up

The Supabase security check currently reports that **Leaked Password Protection is disabled**. Supabase documents this feature as available on Pro and above. If the project plan supports it, enable it in the [Auth password settings](https://supabase.com/dashboard/project/oxwdlpokizgktjxrivlg/auth/providers?provider=Email) to block known-compromised passwords. See the [official password security guide](https://supabase.com/docs/guides/auth/password-security). The check also reports that public.admin_logs has RLS enabled but no policies; this currently keeps that table inaccessible through ordinary client queries. Do not add a broad public policy just to silence the warning.

## Local changes and deployment

1. Edit index.html in the repository.
2. Commit changes to the main branch.
3. Wait for the **CreatorHub quality checks** GitHub Actions workflow to pass.
4. GitHub Pages publishes the updated site from the repository's configured Pages source.

## Project principles

- Preserve existing pages and working Supabase flows when changing the UI.
- Keep the visual identity white and light blue, with careful spacing and mobile-first behavior.
- Do not trust frontend-only role checks for authorization; enforce permissions with RLS or server-side logic.
- Do not change production database schema or access policies without a clear reason and a verified plan.
- Distinguish automated source validation from real browser and end-to-end testing.

## Database migrations

SQL changes are tracked in `supabase/migrations/`. The conversation-membership RLS hardening migration (`20261213111500_fix_conversation_membership_rls.sql`) has already been applied to the connected CreatorHub Supabase project. Review each migration before applying it to another project; GitHub Pages does not execute SQL migrations automatically.
