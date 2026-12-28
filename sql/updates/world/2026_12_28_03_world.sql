-- Dun Morogh, Ironforge Airfield: the battle against the Dark Irons is not happening and the Dark Irons look dead.
-- Cause: Dark Iron Invader (41924) carries 0x20000000, the Feign Death flag, so all 72 living invaders lie on the
--   ground. The airfield's defenders (41897, 41898, 41909) carry UNIT_FLAG_STUNNED (0x40000), which stops them from
--   casting. The separate "Dark Iron Invader (Corpse)" (41899) is meant to look dead and is left alone.
-- Fix: clear both flags and give both sides the airfield C++ AI (zone_dun_morogh.cpp, built on SmartAI so their
--   smart_scripts abilities still run): defenders pick fights with the nearest attacker, neither side can take the
--   other below 85% health, and player damage is unchanged.
-- Needs the matching worldserver build and a restart.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x20000000 WHERE `entry` = 41924;
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x40000 WHERE `entry` IN (41897, 41898, 41909);
UPDATE `creature_template` SET `ScriptName` = 'npc_ironforge_airfield_attacker' WHERE `entry` IN (41902, 41924);
UPDATE `creature_template` SET `ScriptName` = 'npc_ironforge_airfield_defender' WHERE `entry` IN (41897, 41898, 41909);
