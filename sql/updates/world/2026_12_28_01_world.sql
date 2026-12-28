-- Dun Morogh, Ironband's Compound: two Captain Belds (6124) stand about 7 yards apart.
-- Cause: he is a unique quest target but was spawned twice (170301 and 170347).
-- Fix: keep 170301, inside the building on the same floor as his Dark Iron Spies, and remove 170347.
-- Needs a worldserver restart.
DELETE FROM `creature` WHERE `guid` = 170347 AND `id` = 6124;
DELETE FROM `creature_addon` WHERE `guid` = 170347;
