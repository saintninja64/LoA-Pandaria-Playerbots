-- Darkmoon Faire: Putting the Crunch in the Frog (quest 29509) - Breaded Frogs vanish in the cauldron, no Crunchy Frog.
-- Cause: Breaded Frog (72057) casts Cook Crunchy Frog (102053), a dummy spell on the Darkmoon Cookpot (54551, two
--   spawns behind Stamp Thunderhorn). The cookpot has no AI and nothing handles the dummy, so Create Crunchy Frog
--   (102363, creates item 72058, the quest objective) is never cast.
-- Fix: give the cookpot SmartAI: on spell hit by 102053, cast 102363 (triggered) on the player who threw the frog.
-- Rollback:
--   DELETE FROM `smart_scripts` WHERE `entryorguid`=54551 AND `source_type`=0;
--   UPDATE `creature_template` SET `AIName`='' WHERE `entry`=54551;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=54551;

DELETE FROM `smart_scripts` WHERE `entryorguid`=54551 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54551,0,0,0,8,0,100,0,102053,0,0,0,0,11,102363,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Darkmoon Cookpot - On Spellhit Cook Crunchy Frog - Cast Create Crunchy Frog on Invoker');
