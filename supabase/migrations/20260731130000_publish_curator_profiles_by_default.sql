-- A curator or administrator profile is public unless someone hides it.
--
-- `is_public` defaulted to false, so a curator's products carried no
-- attribution and their curator page 404'd until an administrator flipped the
-- column by hand. Nothing prompted anyone to, and nothing reported it: decision
-- 24 records the product decision to invert it.
--
-- Shoppers are unaffected. `profiles_public_read` also requires
-- `role in ('curator', 'administrator')`, so a shopper row with this default
-- stays as invisible as it was.
alter table public.profiles
  alter column is_public set default true;

-- The existing profiles predate the default. `profiles_protect_authorization`
-- refuses an `is_public` change unless `private.is_administrator()`, which
-- reads `auth.uid()` and is therefore false inside a migration, so the trigger
-- is disabled for exactly this statement rather than weakened.
alter table public.profiles disable trigger profiles_protect_authorization;

update public.profiles
   set is_public = true
 where role in ('curator', 'administrator')
   and is_active
   and not is_public;

alter table public.profiles enable trigger profiles_protect_authorization;
