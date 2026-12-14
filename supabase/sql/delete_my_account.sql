-- Margo : permet à un utilisateur connecté de supprimer son compte et toutes ses données.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path to ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'not authenticated';
  end if;
  delete from public.likes   where user_id = uid or post_id in (select id from public.posts where user_id = uid);
  delete from public.replies where user_id = uid or post_id in (select id from public.posts where user_id = uid);
  delete from public.posts   where user_id = uid;
  delete from public.market_sales where user_id = uid;
  delete from public.items    where user_id = uid;
  delete from public.settings where user_id = uid;
  delete from public.admins   where user_id = uid;
  delete from public.profiles where id = uid;
  delete from auth.users      where id = uid;
end
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
