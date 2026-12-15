-- Quest 26520 "Saving Foreman Oslow" (Redridge): the Subdued Canyon Ettin (43197) stood still after the
-- Ettin Control Orb summoned it. Spell 80702 summons it as a guardian (SummonProperties 2992), but its AI is
-- SmartAI, which, unlike PetAI, does not start following the owner on summon. Its script only stored the
-- summoner and set it passive, so the player could not bring it within 20 yd of the Huge Boulder (43196)
-- in Lakeshire. Make it follow the summoner (3 yd, behind) on Just Summoned. Data Set 1 from the boulder
-- script still moves it to the boulder, which replaces the follow.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 43197 AND `source_type` = 0 AND `id` = 6;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43197,0,6,0,54,0,100,0,0,0,0,0,0,29,3,3,0,0,0,0,7,0,0,0,0,0,0,0,0,'Subdued Canyon Ettin - On Just Summoned - Follow Summoner');
