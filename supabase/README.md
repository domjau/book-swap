# Database (Supabase)

## Set up a new project

1. Create a Supabase project (EU region), with **automatic RLS on** and **"expose new tables" off**.
2. Open **SQL Editor → New query**, paste the whole of [`migrations/001_init.sql`](migrations/001_init.sql) and click **Run**. It should finish with "Success. No rows returned". Then do the same with [`002_reviews_avatars.sql`](migrations/002_reviews_avatars.sql) (reviews and profile pictures) and [`003_notifications_admin.sql`](migrations/003_notifications_admin.sql) (notifications, moderation tools), then [`005_open_network.sql`](migrations/005_open_network.sql) (one open network for everyone, moderated by admins). Always run the migrations in number order, each one once.
3. **Authentication → URL Configuration**: set **Site URL** to the app's address, e.g. `https://domjau.github.io/book-swap/`, and add the same under **Redirect URLs**.
4. **Authentication → Emails → SMTP Settings**: connect an email provider (e.g. Brevo, Resend or your domain's mailbox). Until then, sign-in emails only reach members of your Supabase team.
   Then, under **Authentication → Emails → Templates**, paste the branded templates from [`email-templates/`](email-templates/README.md) (they show the code, `{{ .Token }}`, in large type). On phones, typing the code is more reliable than the link, because email apps often open links in a different browser.
5. Put the **Project URL** and the **publishable key** in `config.js`. **Never** put the secret / service_role key in the app.

## Notification emails (optional, recommended)

In-app notifications (the bell) work as soon as migration 003 has run. To also send **emails**:

1. **Deploy the email function.** Go to Supabase → **Edge Functions → Deploy a new function → Via editor**. Name it `send-notifications`, paste [`functions/send-notifications/index.ts`](functions/send-notifications/index.ts), and deploy. Then open the function's settings and turn **Verify JWT** off; the function checks its own secret instead.
2. **Add secrets** under Edge Functions → **Secrets**:
   | Name | Value |
   |---|---|
   | `SMTP_HOST` | `smtp.gmail.com` |
   | `SMTP_PORT` | `465` |
   | `SMTP_USER` | `sekusekubookswap@gmail.com` |
   | `SMTP_PASS` | the Gmail **app password** |
   | `SMTP_FROM` | `seku seku <sekusekubookswap@gmail.com>` |
   | `APP_URL` | `https://domjau.github.io/book-swap/` |
   | `CRON_SECRET` | a long random text you make up (e.g. 40 letters and numbers) |
3. **Schedule it.** Under **Database → Extensions**, enable **pg_cron** and **pg_net**. Then open [`migrations/004_schedules.sql`](migrations/004_schedules.sql), replace `YOUR_CRON_SECRET` (twice) with your secret, and run it in the SQL editor. This sets up:
   - handover reminders at 07:00 UTC;
   - "right away" emails every 5 minutes;
   - a daily summary at 17:00 UTC.

Email logic tests: `functions/send-notifications/logic_test.mjs` (15 checks).

## Lithuanian national library lookup (optional, recommended)

When Google Books and Open Library don't know a scanned ISBN (and always for Lithuanian ISBNs 978-609 / 978-9955 / 978-9986), the app asks the National Library of Lithuania's open data on data.gov.lt through the `isbn-lookup` Edge Function. Until it's deployed, the app simply skips this step.

1. Run [`migrations/006_isbn_lookup.sql`](migrations/006_isbn_lookup.sql) in the SQL editor (cache table, fair-use log and quota function; only the function can use them). Then run the security advisor.
2. **Edge Functions → Deploy a new function**, name it `isbn-lookup`, and add both files from [`functions/isbn-lookup/`](functions/isbn-lookup/) (`index.ts` and `lnb.js`). In the function's settings turn **Verify JWT** off: it checks the member's sign-in itself. No secrets are needed.
3. Try it: add a book with a Lithuanian ISBN, e.g. 978-609-01-1060-7.

How it treats the library's API: it normalises the ISBN and searches the forms cataloguers use (hyphenated ISBN-13 and ISBN-10, then bare digits; this finds about 98% of the ISBNs in a 10,000-record sample), checks that a hit really has this ISBN, caches hits for 90 days and misses for 14 days, starts the three most likely searches at the same time (exact and "contains" for the hyphenated ISBN-13, and the hyphenated ISBN-10), then at most two more only if nothing was found (8 s each, 24 s in total), and allows 30 library calls per member and 300 for the whole app per hour. Errors are not cached, and the app carries on without the library.

Helper tests: `npm i --no-save isbn3@2.0.13 && node supabase/functions/isbn-lookup/lnb_test.mjs` (35 checks) and `bash supabase/tests/isbn_lookup_test.sh` (16 checks for migration 006).

## Privacy and safety (migration 007)

Run [`migrations/007_privacy_safety.sql`](migrations/007_privacy_safety.sql) in the SQL editor, then the security advisor. It adds:

- **Delete my account** and **Download my data** on the server (`delete_my_account()`, `export_my_data()`). The app removes the person's photos first. The last admin can't delete their account. A blocked member's email is kept as a SHA-256 hash so deleting and re-creating the account doesn't lift the block.
- **Automatic clean-up** (`cleanup_old_data()`): read notifications after 90 days, all after a year, chats of finished or declined swaps after 12 months (finished swaps stay because reviews hang on them), declined requests after 12 months, unanswered ones after 6 months. It runs daily at 03:30 UTC once **pg_cron** is on. If pg_cron was off when you ran 007, run this after turning it on:
  ```sql
  select cron.schedule('cleanup-old-data', '30 3 * * *', $$ select public.cleanup_old_data(); $$);
  ```
- **Statement of reasons**: when an admin hides a listing or removes a member, and when a listing is hidden automatically, the member gets a `moderation` notification (always shown in the app and always emailed) with the reason and how to object.
- **Auto-hide** of a listing after reports from 3 different members, until an admin looks at it.
- **Daily limits**: books 40 (new accounts, first 7 days) / 100, requests 5 / 20, chat messages 100 / 300. Admins have none.
- **Blocked words** (LT/ES/EN, PT in migration 010) in listings, wish lists, names, chat and reviews. Add more in the SQL editor: `insert into public.blocked_terms (term, prefix) values ('word', false);` (`prefix = true` also blocks words that start with it).
- **Names that pose as admins** (admin, moderator, seku seku, support, official …) are refused, except for real admins.

Tests: `bash supabase/tests/privacy_safety_test.sh` (50 checks).

## Portuguese blocked words (migration 010)

Run [`migrations/010_blocked_words_pt.sql`](migrations/010_blocked_words_pt.sql) after 007 (it only adds rows to `blocked_terms`, safe to run twice). Tests: `bash supabase/tests/blocked_words_pt_test.sh` (8 checks).

## Download my data + faster access rules (migration 011)

[`migrations/011_export_received_speed.sql`](migrations/011_export_received_speed.sql) adds "Books I got" (`books_received`, without the member id) to `export_my_data()` and rewrites the 19 access rules so `auth.uid()` is read once per query (advisor 0003). Same rules, same results; safe to run twice. Applied on 6 Dec 2026.

## Shared catalogue (migration 008)

Run [`migrations/008_catalogue.sql`](migrations/008_catalogue.sql) after 007, then the security advisor. Every listing with an ISBN saves its typed-in details (title, author, description, language, topics, age; no photos, no member id) in `catalogue`. The app checks it right after the books on the shelves and before Google Books, so the next family that scans the same book gets the details instantly, even when the first listing is gone. Members can read it; only the trigger writes it. Tests: `bash supabase/tests/catalogue_test.sh` (10 checks).

## Backups (free plan)

The free plan has no downloadable backups, so `.github/workflows/backup.yml` makes one every Sunday at 02:40 UTC:
an encrypted `pg_dump` of the `public`, `auth` and `storage` schemas, kept 90 days under **Actions → backup → Artifacts**.
It needs two repository secrets: `SUPABASE_DB_URL` (Supabase → **Connect** → **Session pooler** URI, with the database
password filled in) and `BACKUP_PASSPHRASE` (keep a copy in your password manager). Without them the run is skipped with a warning.
Photos in `book-photos` are not included. Run it any time with **Run workflow**.

Restore (on a computer with PostgreSQL 17 tools):
```bash
gpg --decrypt seku-db-YYYY-MM-DD.dump.gpg > seku.dump          # asks for the passphrase
pg_restore --list seku.dump                                     # see what's inside
pg_restore --no-owner --no-privileges --data-only --schema=public -d "$NEW_DB_URL" seku.dump   # e.g. into a fresh project after migrations 001–011
```

The `uptime` workflow calls the database every 3 hours, which keeps a free project from pausing. GitHub turns off
scheduled workflows in a repository with no commits for 60 days; it emails a warning first, and one click re-enables them.

## Admins

There is **one open network**: anyone can sign up with their email, and everyone sees everyone's listings. There are no communities, invite codes or organisers. Moderation is done by **admins**.

- **The first admin (you)**: sign up in the app first, then run this once in the SQL editor with your own email:
  ```sql
  insert into public.platform_admins (user_id)
  select id from auth.users where email = 'you@example.com';
  ```
- **More admins**: ask the person to sign up in the app. Then open **Profile → Admin panel → Admins**, type their email and tap **Add admin**. You can remove admins there too; the last admin can't be removed.
- Admins see the tabs **Overview** (stats, announcement to everyone), **Members** (remove and block), **Reports** (read the reported conversation, hide a listing, resolve), **Admins** and **Log**. Every admin action is written to the moderation log.

## What the schema does

- Every table has row-level security, and logged-out visitors can read nothing.
- Only signed-in members can see listings and profiles. Requests and chat are visible only to the two people involved.
- All status changes (accept, schedule handover, done) go through `SECURITY DEFINER` functions that check the caller.
- Photos are stored in a private bucket at `book-photos/{group}/{user}/…`, as JPEG only, max 600 KB.
- Chat and request messages with e-book files or file-sharing links are refused by the database itself.

## Security tests

`tests/rls_test.sh` runs 107 checks for migrations 001–003, and `tests/network_test.sh` runs 46 checks for the open network and admins (001–005). against a local PostgreSQL with a small Supabase imitation (`tests/local_supabase_stub.sql`). The first covers three users in two groups: reading, writing and status changes across groups, posting as someone else, and photo upload and read rules.

```bash
sudo -u postgres psql -f supabase/tests/local_supabase_stub.sql
sudo -u postgres psql -d bs -f supabase/migrations/001_init.sql
sudo -u postgres psql -d bs -f supabase/migrations/002_reviews_avatars.sql
sudo -u postgres psql -d bs -f supabase/migrations/003_notifications_admin.sql
bash supabase/tests/rls_test.sh      # expects: 107 passed, 0 failed
bash supabase/tests/network_test.sh  # runs 001–005 on a fresh database; expects: 46 passed, 0 failed
```
