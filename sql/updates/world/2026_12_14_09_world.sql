-- Darkmoon Faire: Tonk Commander arena - Enemy MiniZeps travel bunched together, one Enemy Tonk is doubled.
-- Cause: all six Enemy MiniZeps (54643) follow their own copy of the same 23-point loop (about 56 yd around the
--   arena), and every copy starts at the same point 1, so they all drive to one spot first and then circle in clumps.
--   Point 23 repeats point 22. Enemy Tonks 303907 and 303940 (54642) spawn 0.5 yd apart on the same path.
-- Fix: drop the repeated point 23, rotate each zep's copy of the loop so the six start 0/4/7/11/15/18 points along it
--   (about 9 yd apart), move each spawn onto its new point 1, and remove the duplicate tonk 303940.
-- Rollback (restore the original path order, point 23, spawns and tonk 303940):
--   UPDATE `waypoint_data` SET `point`=CASE `id` WHEN 303911 THEN `point`+100 WHEN 303912 THEN ((`point`+3)%22)+101
--     WHEN 303946 THEN ((`point`+6)%22)+101 WHEN 303954 THEN ((`point`+10)%22)+101 WHEN 304004 THEN ((`point`+14)%22)+101
--     WHEN 304007 THEN ((`point`+17)%22)+101 END WHERE `id` IN (303911,303912,303946,303954,304004,304007);
--   UPDATE `waypoint_data` SET `point`=`point`-100 WHERE `id` IN (303911,303912,303946,303954,304004,304007) AND `point`>100;
--   INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
--     (303911,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0),(303912,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0),
--     (303946,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0),(303954,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0),
--     (304004,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0),(304007,23,-4134.29,6298.37,13.1168,0,0,0,0,100,0);
--   UPDATE `creature` SET `position_x`=-4139.74,`position_y`=6298.31,`position_z`=13.1168,`orientation`=2.95564 WHERE `guid`=303911;
--   UPDATE `creature` SET `position_x`=-4135.57,`position_y`=6297.96,`position_z`=13.2001,`orientation`=3.1923  WHERE `guid`=303912;
--   UPDATE `creature` SET `position_x`=-4144.46,`position_y`=6301.44,`position_z`=13.1168,`orientation`=2.06009 WHERE `guid`=303946;
--   UPDATE `creature` SET `position_x`=-4140.32,`position_y`=6298.42,`position_z`=13.1168,`orientation`=2.95564 WHERE `guid`=303954;
--   UPDATE `creature` SET `position_x`=-4140.91,`position_y`=6298.53,`position_z`=13.1168,`orientation`=2.95564 WHERE `guid`=304004;
--   UPDATE `creature` SET `position_x`=-4129.81,`position_y`=6313.17,`position_z`=13.1168,`orientation`=5.08935 WHERE `guid`=304007;
--   INSERT INTO `creature` VALUES (303940,54642,974,5861,5870,1,1,0,0,15381,0,-4140.75,6295.12,13.1371,2.74784,300,0,0,0,100,100,2,0,0,0,0,0,'',0,0);
--   INSERT INTO `creature_addon` VALUES (303940,303940,0,0,0,0,0,1,0,0,0,0,0,0,'27747 102222');
--   INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (75,303940);
--   INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
--     (303940,1,-4133.41,6294.24,13.1168,0,0,0,0,100,0),(303940,2,-4132.54,6294.74,13.1168,0,0,0,0,100,0),
--     (303940,3,-4134.82,6293.96,13.1168,0,0,0,0,100,0),(303940,4,-4136.81,6293.94,13.1168,0,0,0,0,100,0),
--     (303940,5,-4139.58,6294.63,13.1168,0,0,0,0,100,0),(303940,6,-4141.24,6295.32,13.1456,0,0,0,0,100,0),
--     (303940,7,-4144.01,6296.85,13.1293,0,0,0,0,100,0),(303940,8,-4145.52,6298.58,13.1168,0,0,0,0,100,0),
--     (303940,9,-4145.52,6298.58,13.1168,0,0,0,0,100,0);

-- Enemy MiniZeps: stagger the shared loop. Only runs on paths still in their original 23-point form.
SET @ZEPS_UNTOUCHED := (SELECT COUNT(*) FROM `waypoint_data`
  WHERE `id` IN (303911,303912,303946,303954,304004,304007) AND `point`=23);

DELETE FROM `waypoint_data` WHERE `id` IN (303911,303912,303946,303954,304004,304007) AND `point`=23 AND @ZEPS_UNTOUCHED=6;

-- new point = ((old point - 1 - offset) mod 22) + 1, written via +100 to avoid key clashes
UPDATE `waypoint_data` SET `point`=CASE `id`
    WHEN 303911 THEN `point`+100
    WHEN 303912 THEN ((`point`+17)%22)+101
    WHEN 303946 THEN ((`point`+14)%22)+101
    WHEN 303954 THEN ((`point`+10)%22)+101
    WHEN 304004 THEN ((`point`+6)%22)+101
    WHEN 304007 THEN ((`point`+3)%22)+101
  END
  WHERE `id` IN (303911,303912,303946,303954,304004,304007) AND @ZEPS_UNTOUCHED=6;
UPDATE `waypoint_data` SET `point`=`point`-100
  WHERE `id` IN (303911,303912,303946,303954,304004,304007) AND `point`>100;

UPDATE `creature` SET `position_x`=-4134.57,`position_y`=6298.01,`position_z`=13.2001,`orientation`=3.1916 WHERE `guid`=303911 AND `id`=54643;
UPDATE `creature` SET `position_x`=-4141.69,`position_y`=6298.68,`position_z`=13.1168,`orientation`=2.5825 WHERE `guid`=303912 AND `id`=54643;
UPDATE `creature` SET `position_x`=-4145.34,`position_y`=6304.31,`position_z`=13.1168,`orientation`=1.2325 WHERE `guid`=303946 AND `id`=54643;
UPDATE `creature` SET `position_x`=-4139.56,`position_y`=6314.34,`position_z`=13.1168,`orientation`=0.3661 WHERE `guid`=303954 AND `id`=54643;
UPDATE `creature` SET `position_x`=-4129.55,`position_y`=6312.52,`position_z`=13.1168,`orientation`=4.7314 WHERE `guid`=304004 AND `id`=54643;
UPDATE `creature` SET `position_x`=-4129.29,`position_y`=6302.96,`position_z`=13.1168,`orientation`=4.2924 WHERE `guid`=304007 AND `id`=54643;

-- Enemy Tonk 303940 duplicates 303907 (same path, 0.5 yd apart).
DELETE FROM `game_event_creature` WHERE `guid`=303940;
DELETE FROM `creature_addon` WHERE `guid`=303940;
DELETE FROM `waypoint_data` WHERE `id`=303940;
DELETE FROM `creature` WHERE `guid`=303940 AND `id`=54642;
