-- seku seku – 011: "Books I got" in Download my data; faster access rules.
-- 1) export_my_data() now includes received_books (the member's own list).
-- 2) The 19 access rules that call auth.uid() now call it once per query, not once per row
--    (Supabase advisor 0003 auth_rls_initplan). Same rules, same results. Safe to run twice.
begin;

alter policy books_delete on public.books
  using ((owner_id = (select auth.uid())) AND (status <> 'reserved'::text));
alter policy books_insert on public.books
  with check ((owner_id = (select auth.uid())) AND is_member(group_id));
alter policy books_read on public.books
  using (is_member(group_id) AND ((NOT hidden) OR (owner_id = (select auth.uid())) OR is_organiser(group_id)));
alter policy books_update on public.books
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));
alter policy members_leave on public.members
  using (user_id = (select auth.uid()));
alter policy members_update_self on public.members
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
alter policy messages_insert on public.messages
  with check ((kind = 'user'::text) AND (sender_id = (select auth.uid())) AND is_party(request_id) AND (NOT looks_like_copy_sharing(body)) AND (EXISTS ( SELECT 1 FROM requests r WHERE ((r.id = messages.request_id) AND (r.status <> 'declined'::text)))));
alter policy prefs_own_insert on public.notification_prefs
  with check (user_id = (select auth.uid()));
alter policy prefs_own_read on public.notification_prefs
  using (user_id = (select auth.uid()));
alter policy prefs_own_update on public.notification_prefs
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
alter policy notifications_own_delete on public.notifications
  using (user_id = (select auth.uid()));
alter policy notifications_own_read on public.notifications
  using (user_id = (select auth.uid()));
alter policy notifications_own_update on public.notifications
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
alter policy received_delete on public.received_books
  using (user_id = (select auth.uid()));
alter policy received_read on public.received_books
  using (user_id = (select auth.uid()));
alter policy reports_insert on public.reports
  with check ((reporter_id = (select auth.uid())) AND is_member(group_id));
alter policy requests_read on public.requests
  using (((select auth.uid()) = requester_id) OR ((select auth.uid()) = owner_id));
alter policy wishes_delete on public.wishes
  using (owner_id = (select auth.uid()));
alter policy wishes_insert on public.wishes
  with check ((owner_id = (select auth.uid())) AND is_member(group_id));

-- ======================================================================= Download my data
create or replace function public.export_my_data()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'not signed in'; end if;
  return jsonb_build_object(
    'exported_at', now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email) from auth.users u where u.id = me),
    'profile', (select to_jsonb(m) from public.members m where m.user_id = me limit 1),
    'notification_settings', (select to_jsonb(p) from public.notification_prefs p where p.user_id = me),
    'books', coalesce((select jsonb_agg(to_jsonb(b) order by b.created_at) from public.books b where b.owner_id = me), '[]'::jsonb),
    'wish_list', coalesce((select jsonb_agg(to_jsonb(w) order by w.created_at) from public.wishes w where w.owner_id = me), '[]'::jsonb),
    'requests', coalesce((select jsonb_agg(to_jsonb(r) || jsonb_build_object(
        'items', coalesce((select jsonb_agg(to_jsonb(i)) from public.request_items i where i.request_id = r.id), '[]'::jsonb),
        'messages', coalesce((select jsonb_agg(jsonb_build_object('from_me', m.sender_id = me, 'kind', m.kind, 'body', m.body,
                    'sys_key', m.sys_key, 'created_at', m.created_at) order by m.created_at) from public.messages m where m.request_id = r.id), '[]'::jsonb))
        order by r.created_at) from public.requests r where me in (r.requester_id, r.owner_id)), '[]'::jsonb),
    'reviews_given', coalesce((select jsonb_agg(to_jsonb(v) order by v.created_at) from public.reviews v where v.reviewer_id = me), '[]'::jsonb),
    'reviews_received', coalesce((select jsonb_agg(to_jsonb(v) order by v.created_at) from public.reviews v where v.reviewee_id = me), '[]'::jsonb),
    'reports_made', coalesce((select jsonb_agg(jsonb_build_object('target_type', p.target_type, 'target_id', p.target_id, 'category', p.category,
                    'reason', p.reason, 'created_at', p.created_at, 'resolved_at', p.resolved_at) order by p.created_at)
                    from public.reports p where p.reporter_id = me), '[]'::jsonb),
    'books_received', coalesce((select jsonb_agg(to_jsonb(g) - 'user_id' order by g.received_at) from public.received_books g where g.user_id = me), '[]'::jsonb),
    'notifications', coalesce((select jsonb_agg(to_jsonb(n) order by n.created_at) from public.notifications n where n.user_id = me), '[]'::jsonb)
  );
end $$;
revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;

commit;
