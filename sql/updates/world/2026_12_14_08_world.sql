-- Darkmoon Faire: Putting the Crunch in the Frog (quest 29509) - frogs only cook when standing on the cauldron.
-- Cause: the Darkmoon Cookpot bunnies (54551) sit inside the cauldron models, which are map geometry; from a few
--   yards away the cauldron rim blocks line of sight, so Cook Crunchy Frog (102053, 10 yd) never hits the bunny
--   and its SmartAI (2026_12_14_07_world.sql) never hands out the Crunchy Frog.
-- Fix: ignore line of sight for 102053 (SPELL_DISABLE_LOS = 64).
-- Rollback:
--   DELETE FROM `disables` WHERE `sourceType`=0 AND `entry`=102053;

DELETE FROM `disables` WHERE `sourceType`=0 AND `entry`=102053;
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(0,102053,64,'','','Ignore LOS - Cook Crunchy Frog (Darkmoon Cookpot)');
