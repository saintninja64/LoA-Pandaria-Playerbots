-- Dun Morogh, The Ultrasafe Personnel Launcher (25839): the launcher seats the player but never fires them,
--   so they have to climb out and walk to Frostmane Retreat.
-- Cause: "Prepare for Launch!" (77424) only puts the player in the seat; nothing cast the launch spell
--   "Ultrasafe Personnel Launcher" (77393: knockback toward the retreat, VLD parachute, quest credit).
-- Fix: give the launcher a C++ AI (zone_dun_morogh.cpp, built on SmartAI so its spellclick quest credit still
--   runs) that ejects the passenger after a short wind-up and has them cast 77393 facing the launcher's heading.
UPDATE `creature_template` SET `ScriptName` = 'npc_ultrasafe_personnel_launcher' WHERE `entry` = 41398;
