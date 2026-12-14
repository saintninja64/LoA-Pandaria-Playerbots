-- Darkmoon Faire: Shooting Gallery (quest 29438 "He Shoots, He Scores!") - targets are lit too briefly to hit.
-- Cause: Rinling (14841) lights a random Target Bunny (24171) every 2 s; the bunny only casts 101010
--   "[DND] Target Indicator - Quick Shot", which lasts 1.25 s, and the Shoot condition (13/1/101872) only accepts
--   targets with 101010. Shoot (101872) has a 333 ms cast and picks its target at cast end, so the real window
--   is ~0.9 s minus latency.
-- Fix (5.4.8 Spell.dbc):
--   * The bunny also casts 102341 "Marked!" (2.5 s) when lit; 101010 stays as the quick-shot visual.
--   * Shoot may hit targets that are Marked! (instead of only the 1.25 s quick-shot aura).
--   * On a hit the bunny drops both auras, so one lit target can't be shot several times.
-- Rollback:
--   UPDATE `conditions` SET `ConditionValue1`=101010,`Comment`='Shoot can hit Target Indicator Aura'
--     WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=101872 AND `ConditionTypeOrReference`=1;
--   DELETE FROM `smart_scripts` WHERE `entryorguid`=24171 AND `source_type`=0 AND `id` IN (2,3,4);
--   UPDATE `smart_scripts` SET `link`=0,`action_param1`=101010,`action_param2`=0,`comment`='Target Bunny - On Data Set - Cast Target Indicator'
--     WHERE `entryorguid`=24171 AND `source_type`=0 AND `id`=0;
--   UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=24171 AND `source_type`=0 AND `id`=1;

UPDATE `conditions` SET `ConditionValue1`=102341,`Comment`='Shoot can hit Marked! Target Bunny'
  WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=101872
    AND `ConditionTypeOrReference`=1 AND `ConditionValue1` IN (101010,102341);

UPDATE `smart_scripts` SET `link`=2,`action_param1`=102341,`action_param2`=2,`comment`='Target Bunny - On Data Set - Cast Marked!'
  WHERE `entryorguid`=24171 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `link`=3
  WHERE `entryorguid`=24171 AND `source_type`=0 AND `id`=1;

DELETE FROM `smart_scripts` WHERE `entryorguid`=24171 AND `source_type`=0 AND `id` IN (2,3,4);
INSERT INTO `smart_scripts`
(`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,
 `action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,
 `target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(24171,0,2,0,61,0,100,0,0,0,0,0,0,11,101010,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Target Bunny - On Data Set - Cast Target Indicator - Quick Shot'),
(24171,0,3,4,61,0,100,0,0,0,0,0,0,28,102341,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Target Bunny - On Spellhit - Remove Marked!'),
(24171,0,4,0,61,0,100,0,0,0,0,0,0,28,101010,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Target Bunny - On Spellhit - Remove Target Indicator');
