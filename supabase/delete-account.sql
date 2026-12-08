-- Know UAV — "delete my account" as a soft delete: the data stays in the database,
-- but the account disappears from the site (leaderboard, emails) and can no longer sign in. Safe to re-run.
alter table public.profiles add column if not exists deleted_at timestamptz;

create or replace function public.delete_my_account(p_confirm text)
returns void language plpgsql security definer set search_path = public, auth as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not signed in'; end if;
  if coalesce(trim(p_confirm), '') <> 'حذف' then raise exception 'confirm required'; end if;
  if exists (select 1 from public.profiles where id = uid and is_admin) then raise exception 'admin account'; end if;
  update public.profiles set deleted_at = now(), blocked = true, avatar_url = null where id = uid;
  update auth.users set banned_until = 'infinity' where id = uid;   -- no more sign-in
  delete from auth.sessions where user_id = uid;                    -- end every open session
end $$;
revoke all on function public.delete_my_account(text) from public, anon;
grant execute on function public.delete_my_account(text) to authenticated;
