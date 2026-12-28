-- Ironforge (around 37,75): a Long-tailed Mole (48972) is stuck on a table and cannot be pet battled.
-- Cause: spawn 180829 sits inside the table: its height is the floor's (503.87), with the table top (504.75) right
--   above it. The wild battle pet that replaces it spawns at the same spot.
-- Fix: move it about 50 yards to open, level street with 15 clear yards on every side.
-- Needs a worldserver restart.
UPDATE `creature` SET `position_x` = -4933, `position_y` = -972, `position_z` = 501.502 WHERE `guid` = 180829 AND `id` = 48972;
