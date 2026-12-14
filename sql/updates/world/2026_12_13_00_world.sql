-- Darkmoon Faire: Whack-a-Gnoll (quest 29463 "It's Hammer Time") - no gnolls appear after Mola starts the game.
-- Cause: the barrels (54546) cast the summon spells on themselves. 102036/102043/102044 use SummonProperties 2841
--   (flags 0x810, includes SUMMON_PROP_FLAG_PERSONAL_SPAWN 0x10). That makes the summoned gnoll visible only to
--   the caster, so a gnoll cast by a barrel is visible only to that barrel and no player sees it. Also, 102043 (Baby)
--   and 102044 (Hogger) need the caster to have aura 101612 "Whack-a-Gnoll!" (SpellAuraRestrictions 2337/2338), which
--   a barrel never has. So these summons are meant to be cast by the player, with the barrel as the target
--   (TARGET_DEST_TARGET_ANY, range 1000 yd, instant).
-- Fix: Mola stores the player from the gossip select and sends it to the barrels (target list 1). The barrel action
--   lists then make that player cast the summon on the barrel (CROSS_CAST, triggered: no GCD, no interrupt of
--   Whack!). Each gnoll is visible only to the player who is playing, as on retail.
-- Known limit: if two players start a game within the same 60 s, the barrels summon for the player who started last.
-- Source: 5.4.8 SpellEffect.dbc / SummonProperties.dbc / SpellAuraRestrictions.dbc / SpellMisc.dbc.
-- Rollback:
--   UPDATE `smart_scripts` SET `link`=3 WHERE `entryorguid`=54601 AND `source_type`=0 AND `id`=2;
--   DELETE FROM `smart_scripts` WHERE `entryorguid`=54601 AND `source_type`=0 AND `id` IN (6,7);
--   UPDATE `smart_scripts` SET `action_type`=11,`action_param2`=0,`action_param3`=0,`action_param4`=0
--     WHERE `entryorguid` IN (5454600,5454601,5454602) AND `source_type`=9 AND `id`=0;

-- Mola: gossip select chain 0 -> 1 -> 2 -> 6 (store player) -> 7 (send player to barrels) -> 3 (set data, starts barrels)
UPDATE `smart_scripts` SET `link`=6 WHERE `entryorguid`=54601 AND `source_type`=0 AND `id`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54601 AND `source_type`=0 AND `id` IN (6,7);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54601,0,6,7,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mola - On Gossip Select - Store Player'),
(54601,0,7,3,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,11,54546,100,0,0,0,0,0,0,'Mola - On Gossip Select - Send Player to Whack-a-Gnoll Barrels');

-- Barrels: the stored player casts the summon on the barrel (action 86 CROSS_CAST: spell, castFlags 2 = triggered,
-- caster target 12 = stored list, id 1; target 1 = self, i.e. the barrel).
UPDATE `smart_scripts` SET `action_type`=86,`action_param2`=2,`action_param3`=12,`action_param4`=1,`action_param5`=0,`action_param6`=0,
  `comment`='Whack-a-Gnoll Barrel - On Script - Player Casts Summon Gnoll on Barrel'
  WHERE `entryorguid`=5454600 AND `source_type`=9 AND `id`=0;
UPDATE `smart_scripts` SET `action_type`=86,`action_param2`=2,`action_param3`=12,`action_param4`=1,`action_param5`=0,`action_param6`=0,
  `comment`='Whack-a-Gnoll Barrel - On Script - Player Casts Summon Baby Gnoll on Barrel'
  WHERE `entryorguid`=5454601 AND `source_type`=9 AND `id`=0;
UPDATE `smart_scripts` SET `action_type`=86,`action_param2`=2,`action_param3`=12,`action_param4`=1,`action_param5`=0,`action_param6`=0,
  `comment`='Whack-a-Gnoll Barrel - On Script - Player Casts Summon Hogger Gnoll on Barrel'
  WHERE `entryorguid`=5454602 AND `source_type`=9 AND `id`=0;
