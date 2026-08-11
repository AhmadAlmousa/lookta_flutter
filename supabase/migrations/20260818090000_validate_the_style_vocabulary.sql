-- Give `homepage_blocks.style` a vocabulary, and refuse anything outside it.
--
-- Phase 4 of decision 36. The brief was "flexibility and creativity freedom",
-- and the answer is a wide vocabulary bought with one rule: **every style
-- value is an enum that resolves through the theme — never a raw colour, never
-- a raw length.**
--
-- That single rule is what buys the freedom rather than limiting it. Because
-- no author can enter a colour, contrast cannot be authored wrong; because no
-- author can enter a length, nothing breaks in Arabic, in dark mode, at a
-- large text scale, or on a narrow phone. The constraint is on what can be
-- *typed*, not on what can be expressed: a hero-led magazine Home and a dense
-- catalogue Home are both reachable, and an off-theme one is not.
--
-- Validated here rather than only in the editor because the editor is not the
-- only thing that can write this column. A script, a future client, or a
-- restored revision from a build that allowed more must all be refused at the
-- boundary that stores the row.
create or replace function private.homepage_style_is_valid(p_style jsonb)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select jsonb_typeof(p_style) = 'object'
    and not exists (
      select 1
      from jsonb_each(p_style) as entry(key, value)
      where not case entry.key
        -- The six signal roles the theme already defines, each of which
        -- clears 4.5:1 on both grounds. A colour wheel is exactly what this
        -- refuses: it is the one control that can make a page unreadable.
        when 'accent' then entry.value #>> '{}' = any (array[
          'coral', 'lime', 'olive', 'blue', 'plum', 'terracotta', 'none'
        ])
        when 'surface' then entry.value #>> '{}' = any (array[
          'paper', 'card', 'sunk', 'accent_wash', 'image'
        ])
        when 'image_source' then entry.value #>> '{}' = any (array[
          'artwork', 'first_product', 'uploaded'
        ])
        when 'image_fit' then entry.value #>> '{}' = any (array[
          'cover', 'contain'
        ])
        -- Nine points, so a square crop of a wide photograph does not cut the
        -- product out of it. Named rather than numeric for the same reason
        -- everything else here is: a percentage is a length.
        when 'image_focal' then entry.value #>> '{}' = any (array[
          'top_start', 'top', 'top_end',
          'start', 'center', 'end',
          'bottom_start', 'bottom', 'bottom_end'
        ])
        -- Direction is logical, so it mirrors in Arabic along with the text it
        -- protects. Required wherever text sits over an image: white type on
        -- an unknown photograph is the one contrast failure a theme cannot
        -- prevent on its own.
        when 'overlay' then entry.value #>> '{}' = any (array[
          'none', 'scrim', 'gradient_bottom', 'gradient_start'
        ])
        when 'text_placement' then entry.value #>> '{}' = any (array[
          'below', 'over_top', 'over_bottom', 'over_center'
        ])
        -- Mapped to the existing type scale rather than to point sizes, so a
        -- reader who enlarged their text keeps the hierarchy an editor chose.
        when 'text_scale' then entry.value #>> '{}' = any (array[
          's', 'm', 'l', 'xl'
        ])
        when 'aspect' then entry.value #>> '{}' = any (array[
          'auto', 'square', 'portrait', 'landscape', 'panorama'
        ])
        when 'corner' then entry.value #>> '{}' = any (array[
          'theme', 'square', 'round'
        ])
        when 'emphasis' then entry.value #>> '{}' = any (array[
          'flat', 'lifted'
        ])
        -- How much a tile says, which matters more at a small span than any
        -- colour does.
        when 'show_price' then jsonb_typeof(entry.value) = 'boolean'
        when 'show_curator' then jsonb_typeof(entry.value) = 'boolean'
        when 'show_count' then jsonb_typeof(entry.value) = 'boolean'
        when 'show_view_all' then jsonb_typeof(entry.value) = 'boolean'
        -- An unknown key is refused rather than ignored. A key nothing reads
        -- is a setting an administrator believes they changed.
        else false
      end
    );
$$;

grant execute on function private.homepage_style_is_valid(jsonb)
to anon, authenticated, service_role;

-- Replaces the shape-only check the table shipped with.
alter table public.homepage_blocks
  drop constraint if exists homepage_blocks_style_check;
alter table public.homepage_blocks
  add constraint homepage_blocks_style_valid
  check (private.homepage_style_is_valid(style));

comment on column public.homepage_blocks.style is
  'Theme-resolved enums only, validated by private.homepage_style_is_valid. '
  'No colour and no length is ever stored here: that is what makes the '
  'vocabulary safe to expose in full. See decision 36.';

-- The style rides out to both clients, so a block can be drawn the way it was
-- authored rather than the way its presentation defaults.
--
-- `home_sections_locale` already returns `style`; this only records that it is
-- now a validated object rather than an opaque one, so no function change is
-- needed here.
