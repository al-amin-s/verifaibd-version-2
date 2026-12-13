REVOKE UPDATE,DELETE,TRUNCATE ON public.community_posts FROM PUBLIC,anon,authenticated;
REVOKE UPDATE(support_count) ON public.community_posts FROM PUBLIC,anon,authenticated;
REVOKE EXECUTE ON FUNCTION public.handle_new_user(),public.prevent_community_post_tampering(),public.prevent_role_change() FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.is_admin(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO anon,authenticated,service_role;
CREATE POLICY post_identity ON public.community_posts AS RESTRICTIVE FOR INSERT TO anon,authenticated
 WITH CHECK (support_count=0 AND (user_id IS NULL OR user_id=auth.uid()));
REVOKE INSERT,UPDATE,DELETE ON public.profiles FROM PUBLIC,anon,authenticated,service_role;
GRANT UPDATE(display_name,full_name,organization) ON public.profiles TO authenticated,service_role;
