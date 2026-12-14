-- Darkmoon Faire: Tonk Commander (quest 29434) - the Steam Tonk spawns next to Finlay, outside the arena.
-- Cause: Finlay Coolshot (54605) gossip chain was 0 -> 1 -> 2 -> 3 -> 4 -> 5, and row 6 teleports the summoned
--   Steam Tonk (54588, vehicle; the player rides it via 100752) into the arena at (-4132.02, 6318.45).
--   Row 5 never existed, so 2026_10_29_963v_invalid_smartai_links.sql cut 4 -> 5, leaving row 6 orphaned:
--   the Tonk stays where 100752 summons it (in front of the player, next to Finlay).
-- Fix: link 4 -> 6, and let row 6 find the Tonk within 20 yd of Finlay instead of 5 (the player can talk to
--   Finlay from several yards away and the Tonk is summoned in front of the player).
-- Rollback:
--   UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=54605 AND `source_type`=0 AND `id`=4;
--   UPDATE `smart_scripts` SET `target_param2`=5 WHERE `entryorguid`=54605 AND `source_type`=0 AND `id`=6;

UPDATE `smart_scripts` SET `link`=6
  WHERE `entryorguid`=54605 AND `source_type`=0 AND `id`=4 AND `link` IN (0,6);
UPDATE `smart_scripts` SET `target_param2`=20
  WHERE `entryorguid`=54605 AND `source_type`=0 AND `id`=6 AND `target_type`=19 AND `target_param1`=54588;
