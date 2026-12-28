-- Dun Morogh, Frostmane Front: Kharanos Mountaineers and Frostmane Scouts stand side by side instead of fighting.
-- Cause: Kharanos Mountaineer (41181) carries UNIT_FLAG_IMMUNE_TO_NPC (0x200), so the scouts can't attack them and
--   they can't attack the scouts; nothing scripted the battle either.
-- Fix: clear the flag and give both sides the Frostmane Front C++ AI (zone_dun_morogh.cpp, built on SmartAI so their
--   existing smart_scripts abilities still run). Mountaineers pick a fight with the nearest scout; neither side can
--   take the other below 85% health, so the front never empties; player damage is unchanged.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x200, `ScriptName` = 'npc_frostmane_front_mountaineer' WHERE `entry` = 41181;
UPDATE `creature_template` SET `ScriptName` = 'npc_frostmane_front_scout' WHERE `entry` = 41175;
