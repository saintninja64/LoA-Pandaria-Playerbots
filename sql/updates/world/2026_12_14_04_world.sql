-- Darkmoon Faire: Shooting Gallery (quest 29438) - shots from behind the counter almost never hit.
-- Cause: Shoot (101872) is TARGET_UNIT_CONE_ENTRY with a 1 degree cone (SpellTargetRestrictions 7031), so a shot
--   only connects when the player faces a target almost exactly; the core only relaxes the cone within 3 yd
--   (standing on the counter).
-- Fix: spell_darkmoon_shooting_gallery_shoot (src/server/scripts/World/darkmoon_island.cpp) picks the Marked! target
--   closest to the player's facing (within 30 degrees) when the cone finds nothing. Needs the C++ build.
-- Rollback:
--   DELETE FROM `spell_script_names` WHERE `spell_id`=101872 AND `ScriptName`='spell_darkmoon_shooting_gallery_shoot';

DELETE FROM `spell_script_names` WHERE `spell_id`=101872 AND `ScriptName`='spell_darkmoon_shooting_gallery_shoot';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (101872,'spell_darkmoon_shooting_gallery_shoot');
