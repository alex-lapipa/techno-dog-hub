-- These maintenance RPCs are called exclusively by backend workers using service_role.
-- Declare each function by its exact signature to leave other RPCs untouched.
REVOKE EXECUTE ON FUNCTION
  public.claim_next_media_job(),
  public.cleanup_old_api_usage(),
  public.cleanup_old_ip_rate_limits(),
  public.cleanup_public_rate_limits()
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
  public.claim_next_media_job(),
  public.cleanup_old_api_usage(),
  public.cleanup_old_ip_rate_limits(),
  public.cleanup_public_rate_limits()
TO service_role;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM unnest(ARRAY[
      'public.claim_next_media_job()',
      'public.cleanup_old_api_usage()',
      'public.cleanup_old_ip_rate_limits()',
      'public.cleanup_public_rate_limits()'
    ]) AS maintenance(signature)
    WHERE has_function_privilege('anon', signature, 'EXECUTE')
       OR has_function_privilege('authenticated', signature, 'EXECUTE')
       OR NOT has_function_privilege('service_role', signature, 'EXECUTE')
  ) THEN
    RAISE EXCEPTION 'Maintenance RPC grants do not match the backend-only contract';
  END IF;
END
$$;
