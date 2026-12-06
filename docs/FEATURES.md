# Features & roadmap

✅ = in the prototype · 🟠 = first real version (MVP) · ⚪ = later

## Core
| Feature | Status |
|---|---|
| UI in Lithuanian, Spanish, English, Portuguese; easy to add more | ✅ |
| Book-language filter (separate from UI language) | ✅ |
| Topics: dinosaurs, fairies & magic, animals, space, monsters, funny, bedtime, feelings, learning | ✅ |
| Age groups 0–3, 3–6, 7–9, 10+ | ✅ |
| Search by title / author | ✅ |
| Swap / sell (price) / give away | ✅ |
| Scan ISBN → prefill from own catalogue, Google Books, Open Library | ✅ |
| Shared catalogue: typed-in details saved per ISBN for the next scan | ✅ |
| Search by title when adding | ✅ |
| Manual entry fallback | ✅ |
| 1–4 own photos required (cover and wear), 720 px, metadata stripped | ✅ |
| ISBN shown while looking up and in the found / not found message | ✅ |
| Anti-piracy: chat blocks e-book files and file-sharing links; terms §6a and §11 | ✅ |
| Bundled requests per owner, offer own books in return | ✅ |
| Chat per request, quick replies, accept some or all, decline | ✅ |
| Handover card (date + place), mark handed over | ✅ |
| Reserved / gone status | ✅ |
| Profile stats + badges | ✅ |
| Member reviews: 1–5 little books + comment after a finished exchange (one per person per exchange, editable) | ✅ |
| Profile picture (square, 256 px, metadata removed) | ✅ |
| Sold / donated / exchanged counts on profiles and member pages | ✅ |
| Download my data / delete my account (server) | ✅ |
| Privacy notice, data sources page, report page for non-members (LT/ES/EN/PT) | ✅ |
| 18+ confirmation at sign-up | ✅ |
| Safety: blocked words, names can't pose as admins, daily limits, auto-hide after 3 reports, scam warnings in chat, statement of reasons | ✅ |
| Automatic clean-up of old notifications and chats | ✅ (needs pg_cron) |
| Terms of use (LT/ES/EN/PT), required at sign-up, re-accept on new version | ✅ |
| Country + postal code at sign-up (format check for common countries), shown on books & members, "Near me" filter, sorted by distance | ✅ |
| Wish list (add by scan / search / manual), matched against shelves | ✅ |
| "From your wish list" and "They want your books" rows | ✅ |
| Member page with tailored offer: their books you want + your books they want, pre-ticked | ✅ |
| "Wanted by …" on your own books, "On your wish list" on others' | ✅ |
| "Books I got" on the profile: books received in finished exchanges (bought / swapped / gift, date), CSV download, nothing about the other member | ✅ |
| Real accounts, shared database, one open network with open sign-up | ✅ |
| In-app notifications (bell) for 10 member types + 2 admin types, chat notifications bundled | ✅ |
| Notification choices per type (app / email) at sign-up and in profile; email right away / daily / never | ✅ |
| Email notifications in the member's language (Edge Function, scheduled) | ✅ (needs setup) |
| Handover reminder the day before | ✅ (needs schedule) |
| Push notifications on the phone | ⚪ |
| Reports with reasons (didn't show up, inappropriate, piracy, spam, safety, other) on chats, listings and members | ✅ |
| Admin panel: stats, announcements to everyone, members (remove, block), reports (read reported chat, hide listing, resolve), admins (add by email, remove), moderation log | ✅ |
| Installable PWA with offline shell, "add to home screen" prompt, updates without a hard refresh | ✅ |

## Finding books
| Feature | Status |
|---|---|
| Wish list notifications (push when a wished book is listed) | 🟠 |
| Real distance from postal-code centre points | 🟠 |
| Saved searches ("new Lithuanian books, 3–6") | ⚪ |
| Series grouping ("4 of 9 available") | ⚪ |

## Keeping shelves fresh
| Feature | Status |
|---|---|
| Bulk add: scan many books, set details once | 🟠 |
| "Still available?" check after 3 months | ⚪ |
| Clear-out mode: mark all as free | ⚪ |
| Lending mode with due date + return reminder | ⚪ |

## Community & fun
| Feature | Status |
|---|---|
| Group stats ("120 books swapped this year") | ⚪ |
| Book of the month (admin pick) | ⚪ |
| Short reviews / "my kids loved this" | ⚪ |
| Swap-day events: mark what you'll bring | ⚪ |
| Yearly recap card | ⚪ |
| Member reliability ("smooth handover") | ⚪ |

## Later / bigger
| Feature | Status |
|---|---|
| Auto-translate chat messages | ⚪ |
| AI-written description when none is found | ⚪ |
| Payment link (MobilePay / Bizum / PayPal handle) | ⚪ |
| Shipping between cities | ⚪ |
