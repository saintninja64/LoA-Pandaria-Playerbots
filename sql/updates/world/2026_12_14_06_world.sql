-- Darkmoon Faire: Tonk Commander (quest 29434) - the Tonk's cannon almost never hits a target.
-- Cause: Cannon (102292, cast by the Darkmoon Steam Tonk 54588) is TARGET_UNIT_CONE_ENTRY with a 7 degree cone
--   (SpellTargetRestrictions 7112) and a 7 yd radius, so a shot only connects when the Tonk faces a target
--   almost exactly; a shot with no target has no missile, so the cannon seems to barely fire.
-- Fix: spell_darkmoon_tonk_cannon (src/server/scripts/World/darkmoon_island.cpp) picks the Tonk Target (33081)
--   closest to the Tonk's facing, within 30 degrees and the spell's 7 yd radius, when the cone finds nothing.
--   Needs the C++ build.
-- Also: Enemy Tonk (54642) / Enemy MiniZep (54643) could be hit, but never destroyed (100 hp, 17 damage a shot,
--   and they regenerate out of combat), they give no quest credit, and they soaked up shots meant for targets.
--   Drop them from the cannon's target conditions; they stay as moving obstacles.
-- Rollback:
--   DELETE FROM `spell_script_names` WHERE `spell_id`=102292 AND `ScriptName`='spell_darkmoon_tonk_cannon';
--   INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
--     (13,1,102292,0,1,31,0,3,54642,0,0,0,0,'','Tonk! can hit Enemy Tonk'),
--     (13,1,102292,0,2,31,0,3,54643,0,0,0,0,'','Tonk! can hit Enemy MiniZep');

DELETE FROM `spell_script_names` WHERE `spell_id`=102292 AND `ScriptName`='spell_darkmoon_tonk_cannon';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (102292,'spell_darkmoon_tonk_cannon');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=102292
  AND `ConditionTypeOrReference`=31 AND `ConditionValue2` IN (54642,54643);
