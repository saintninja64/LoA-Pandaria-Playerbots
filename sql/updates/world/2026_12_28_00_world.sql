-- Dun Morogh, road past Helm's Bed Lake (around 80,48): a cluster of Ironforge Mountaineers (727) stands frozen
--   in the middle of the road.
-- Cause: they are one marching patrol of three that was captured in mid-walk, twice (181021-181023 and
--   169663-169665), and spawned as six stationary guards with no path.
-- Fix: keep one trio and make it a patrol again: 181021 leads, 181022 and 181023 walk behind him in formation, back
--   and forth along the road. Remove the duplicate trio. The route is traced from the road bed in the terrain data,
--   not from a sniff.
-- Needs a worldserver restart.
DELETE FROM `creature` WHERE `guid` IN (169663, 169664, 169665) AND `id` = 727;
DELETE FROM `creature_addon` WHERE `guid` IN (169663, 169664, 169665);

UPDATE `creature` SET `MovementType` = 2, `wander_distance` = 0 WHERE `guid` = 181021 AND `id` = 727;
UPDATE `creature_addon` SET `path_id` = 181021 WHERE `guid` = 181021;

DELETE FROM `creature_formations` WHERE `leaderGUID` = 181021 OR `memberGUID` IN (181021, 181022, 181023);
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `dist`, `angle`, `groupAI`, `point_1`, `point_2`) VALUES
(181021, 181021, 0, 0, 515, 0, 0),
(181021, 181022, 2, 45, 515, 0, 0),
(181021, 181023, 2, 315, 515, 0, 0);

DELETE FROM `waypoint_data` WHERE `id` = 181021;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `delay`, `move_flag`) VALUES
(181021, 1, -5513.12, -1800.14, 397.238, 0, 0),
(181021, 2, -5514, -1828, 397.182, 0, 0),
(181021, 3, -5514, -1855, 397.204, 0, 0),
(181021, 4, -5507.5, -1875, 397.232, 0, 0),
(181021, 5, -5494, -1900, 397.182, 0, 0),
(181021, 6, -5486, -1917.5, 397.182, 0, 0),
(181021, 7, -5491, -1935, 398.722, 0, 0),
(181021, 8, -5501, -1952.5, 399.472, 0, 0),
(181021, 9, -5509, -1970, 399.455, 0, 0),
(181021, 10, -5510, -2002, 399.455, 0, 0),
(181021, 11, -5507, -2030, 399.455, 0, 0),
(181021, 12, -5492.5, -2057, 399.455, 0, 0),
(181021, 13, -5476, -2077, 399.455, 0, 0),
(181021, 14, -5452.5, -2084, 399.455, 0, 0),
(181021, 15, -5428, -2090, 399.455, 0, 0),
(181021, 16, -5412, -2101, 399.466, 5000, 0),
(181021, 17, -5428, -2090, 399.455, 0, 0),
(181021, 18, -5452.5, -2084, 399.455, 0, 0),
(181021, 19, -5476, -2077, 399.455, 0, 0),
(181021, 20, -5492.5, -2057, 399.455, 0, 0),
(181021, 21, -5507, -2030, 399.455, 0, 0),
(181021, 22, -5510, -2002, 399.455, 0, 0),
(181021, 23, -5509, -1970, 399.455, 0, 0),
(181021, 24, -5501, -1952.5, 399.472, 0, 0),
(181021, 25, -5491, -1935, 398.722, 0, 0),
(181021, 26, -5486, -1917.5, 397.182, 0, 0),
(181021, 27, -5494, -1900, 397.182, 0, 0),
(181021, 28, -5507.5, -1875, 397.232, 0, 0),
(181021, 29, -5514, -1855, 397.204, 0, 0),
(181021, 30, -5514, -1828, 397.182, 0, 0),
(181021, 31, -5513.12, -1800.14, 397.238, 0, 0),
(181021, 32, -5512.5, -1775, 397.299, 0, 0),
(181021, 33, -5512.5, -1750, 397.182, 0, 0),
(181021, 34, -5515, -1725, 397.246, 0, 0),
(181021, 35, -5518.5, -1704, 396.484, 5000, 0),
(181021, 36, -5515, -1725, 397.246, 0, 0),
(181021, 37, -5512.5, -1750, 397.182, 0, 0),
(181021, 38, -5512.5, -1775, 397.299, 0, 0);
