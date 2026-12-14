-- Darkmoon Faire: Whack-a-Gnoll (quest 29463 "It's Hammer Time") - the Hogger gnoll (54549) gives 1 point instead of 3.
-- Cause: 54549 uses the same SmartAI as the regular gnoll (54444): on Whack! hit (102022) it casts 101835 once.
--   101835 "[DND] Whack-a-Gnoll Kill Credit" is SPELL_EFFECT_KILL_CREDIT (90) for creature 54505, 1 credit per cast,
--   and the 5.4.8 Spell.dbc has no other Whack-a-Gnoll credit spell. So the Hogger has to cast it three times.
-- Fix: chain two more credit casts after the first: 1 -> 3 -> 4 -> 2 (kill unit). All three casts are triggered
--   (castFlags 2) so they don't block each other.
-- Source: 5.4.8 Spell.dbc / SpellEffect.dbc.
-- Rollback:
--   DELETE FROM `smart_scripts` WHERE `entryorguid`=54549 AND `source_type`=0 AND `id` IN (3,4);
--   UPDATE `smart_scripts` SET `link`=2,`action_param2`=0,`comment`='Gnoll - On Spellhit - Give Kill Credit'
--     WHERE `entryorguid`=54549 AND `source_type`=0 AND `id`=1;

UPDATE `smart_scripts` SET `link`=3,`action_param2`=2,`comment`='Hogger Gnoll - On Spellhit - Give Kill Credit (1 of 3)'
  WHERE `entryorguid`=54549 AND `source_type`=0 AND `id`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54549 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54549,0,3,4,61,0,100,0,0,0,0,0,0,11,101835,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hogger Gnoll - On Spellhit - Give Kill Credit (2 of 3)'),
(54549,0,4,2,61,0,100,0,0,0,0,0,0,11,101835,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hogger Gnoll - On Spellhit - Give Kill Credit (3 of 3)');
