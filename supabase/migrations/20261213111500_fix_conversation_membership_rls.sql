-- Restrict conversation membership changes to the conversation creator.
-- This closes the self-join path that allowed any authenticated user to
-- add themselves to an existing conversation when they knew its UUID.
-- No tables or existing messages are modified.

CREATE OR REPLACE FUNCTION private.creatorhub_is_conversation_creator(p_conversation_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM public.conversations c
    WHERE c.id = p_conversation_id
      AND c.created_by = (SELECT auth.uid())
  );
$function$;

REVOKE ALL ON FUNCTION private.creatorhub_is_conversation_creator(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.creatorhub_is_conversation_creator(uuid) TO authenticated;

DROP POLICY IF EXISTS "users add self or creator invites members" ON public.conversation_members;
DROP POLICY IF EXISTS "conversation creators add members" ON public.conversation_members;

CREATE POLICY "conversation creators add members"
ON public.conversation_members
FOR INSERT
TO authenticated
WITH CHECK (private.creatorhub_is_conversation_creator(conversation_id));
