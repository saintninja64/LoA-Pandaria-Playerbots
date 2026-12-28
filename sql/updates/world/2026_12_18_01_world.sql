-- Dun Morogh, Frostmane Retreat: three Covert Operatives (41335) float around the camp under open parachutes.
-- Cause: spawns 170310, 170311 and 170318 carry the Gnomish VLD Parachute aura (77404) permanently in
--   creature_addon. 170311 and 170318 (stacked on the same spot) also run a waypoint loop that lowers them from
--   ~30 yards up to the ground and then floats them straight back up, forever; 170310 stands on the ground with
--   the parachute open.
-- Fix: drop the parachute aura and the waypoint loop, and stand them on the ground in the camp like the other
--   operatives. 170318 moves a couple of yards off 170311 so the two no longer overlap.
UPDATE `creature_addon` SET `path_id` = 0, `auras` = NULL WHERE `guid` IN (170310, 170311, 170318);
DELETE FROM `waypoint_data` WHERE `id` IN (170311, 170318);
UPDATE `creature` SET `MovementType` = 0, `position_x` = -5683.26, `position_y` = -919.283, `position_z` = 399.804 WHERE `guid` = 170311;
UPDATE `creature` SET `MovementType` = 0, `position_x` = -5685.40, `position_y` = -917.10, `position_z` = 399.70, `orientation` = 4.2 WHERE `guid` = 170318;
