-- Darkmoon Faire: Humanoid Cannonball (quest 29436) - landing in the middle of the water ring scores nothing.
-- Cause: npc_darkmoon_cannon_target scores by 2D distance to the kill-credit NPC 54224 (bullseye <= 3 yd: 3 points,
--   near <= 28 yd: 1 point, else miss). 54224 (guid 4044100, from 2026_10_04_86) was spawned at (-4440.18, 6211.33),
--   but the visible ring is "Darkmoon Faire - Cannon Target Bunny" 33068 (guid 303671) at (-4478.05, 6221.60),
--   ~39 yd away. So a landing in the ring's center counted as a miss; only short landings near 54224 scored.
-- Fix: put 54224 on the ring bunny's position.
-- Rollback:
--   UPDATE `creature` SET `position_x`=-4440.18,`position_y`=6211.33,`position_z`=0.224782 WHERE `guid`=4044100;

UPDATE `creature` SET `position_x`=-4478.05,`position_y`=6221.6,`position_z`=0.458685
  WHERE `guid`=4044100 AND `id`=54224;
