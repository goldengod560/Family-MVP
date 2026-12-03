-- FAMILY NFL PICKS 2026 • v0.9.8 WEEK 16 PLAYOFF PREDICTIONS
-- Run this ONCE in the NEW Family NFL Picks Supabase project:
-- Supabase > SQL Editor > New query > paste ALL > Run.
-- SAFE FOR RECOVERED DATA: does not drop/clear any tables, accounts, picks,
-- standings, or previous predictions. Current week is not changed.
-- The web app only uses this function/setting for the Predictions tab.

begin;

-- Back end currently locks once current_week > prediction_lock_week.
-- Move the cutoff from 12 to 16; Week 16 is the last editable week.
update public.family_settings
   set prediction_lock_week=16,
       updated_at=now()
 where season=2026;

-- Keep the existing RPC name/arguments and underlying predictions table.
-- Require 2 different AFC + 2 different NFC conference finalists,
-- and one finalist from each conference for the Super Bowl.
create or replace function public.family_save_predictions(
  p_token text, p_conference text[], p_super_bowl text[]
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_player text;
  v_season integer;
  v_week integer;
  v_lock integer;
  v_afc text[] := array['BAL','BUF','CIN','CLE','DEN','HOU','IND','JAX',
                        'KC','LV','LAC','MIA','NE','NYJ','PIT','TEN'];
  v_nfc text[] := array['ARI','ATL','CAR','CHI','DAL','DET','GB','LAR',
                        'MIN','NO','NYG','PHI','SF','SEA','TB','WSH'];
begin
  v_player := private.session_player(p_token);
  select season, current_week, prediction_lock_week
    into v_season, v_week, v_lock
    from public.family_settings
    order by season desc limit 1;
  if v_season is null then
    return jsonb_build_object('ok', false, 'error', 'Season configuration not found.');
  end if;
  if v_week > v_lock then
    return jsonb_build_object('ok', false, 'error',
      format('Predictions are locked after Week %s.', v_lock));
  end if;
  if coalesce(array_length(p_conference,1),0) <> 4 or
     coalesce(array_length(p_super_bowl,1),0) <> 2 then
    return jsonb_build_object('ok', false, 'error',
      'Pick exactly two AFC and two NFC conference teams, plus two Super Bowl teams.');
  end if;
  if not (p_conference[1] = any(v_afc) and p_conference[2] = any(v_afc)
          and p_conference[3] = any(v_nfc) and p_conference[4] = any(v_nfc)) then
    return jsonb_build_object('ok', false, 'error',
      'Use two AFC teams followed by two NFC teams.');
  end if;
  if p_conference[1] = p_conference[2] or p_conference[3] = p_conference[4] then
    return jsonb_build_object('ok', false, 'error',
      'Choose two different teams in each conference championship.');
  end if;
  if not (p_super_bowl[1] = any(p_conference[1:2]) and
          p_super_bowl[2] = any(p_conference[3:4])) then
    return jsonb_build_object('ok', false, 'error',
      'Super Bowl picks must be one of your AFC picks and one of your NFC picks.');
  end if;

  insert into public.family_predictions(
    season, player_id, conference, super_bowl, updated_at
  ) values (
    v_season, v_player, p_conference, p_super_bowl, now()
  )
  on conflict (season, player_id) do update
    set conference=excluded.conference,
        super_bowl=excluded.super_bowl,
        updated_at=excluded.updated_at;
  return jsonb_build_object('ok',true);
end;
$$;

-- Preserve existing API access policy for the same existing function.
revoke execute on function public.family_save_predictions(text,text[],text[]) from public;
grant execute on function public.family_save_predictions(text,text[],text[]) to anon, authenticated;

commit;

-- Optional read-only confirmation. Shows the Week 16 lock setting.
select season, current_week, prediction_lock_week
from public.family_settings where season=2026;
