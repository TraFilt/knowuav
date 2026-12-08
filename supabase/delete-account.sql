-- Know UAV — let a signed-in user permanently delete their own account. Safe to re-run.
-- Deleting the auth user cascades to profiles, progress, payments, email prefs and the rest.
create or replace function public.delete_my_account(p_confirm text)
returns void language plpgsql security definer set search_path = public, auth as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not signed in'; end if;
  if coalesce(trim(p_confirm), '') <> 'حذف' then raise exception 'confirm required'; end if;
  if exists (select 1 from public.profiles where id = uid and is_admin) then raise exception 'admin account'; end if;
  delete from auth.users where id = uid;
end $$;
revoke all on function public.delete_my_account(text) from public, anon;
grant execute on function public.delete_my_account(text) to authenticated;
