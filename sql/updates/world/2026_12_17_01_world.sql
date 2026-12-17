-- Coldridge Valley: the tunnel to Kharanos caves in when "A Trip to Ironforge" (24490) is turned in.
-- Cause: Hands Springsprocket opens "Follow that Gyro-Copter!" (24491) with "How the whole cave just
--   crumbled like that?", but the rubble that should block Coldridge Pass was never spawned, so the
--   tunnel stayed open.
-- Fix (the client's own mechanism):
--   * spawn Coldridge Tunnel Cave In (gameobject 201711, model G_CAVEIN) in the tunnel mouth, hidden
--     with quest invisibility type 7;
--   * give players who have turned in 24490 "See Coldridge Tunnel Rocks" (spell 70042, detects
--     invisibility type 7) in Coldridge Valley (area 132) and Coldridge Pass (area 800).
--   Characters that have not reached that point still see the tunnel open.
-- Needs a worldserver restart.

SET @OGUID := 4100100;

DELETE FROM `gameobject` WHERE `guid` = @OGUID;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`,
    `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`,
    `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(@OGUID, 201711, 0, 1, 800, 1, 1, 0, 0,
    -6216.0327, 116.96074, 431.66205, 5.760303, 0, 0, 0.2584730, -0.9660185,
    300, 255, 1, '', 0);

DELETE FROM `gameobject_addon` WHERE `guid` = @OGUID;
INSERT INTO `gameobject_addon` (`guid`, `invisibilityType`, `invisibilityValue`) VALUES
(@OGUID, 7, 1);

-- quest_start_status 64 = rewarded
DELETE FROM `spell_area` WHERE `spell` = 70042 AND `area` IN (132, 800);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(70042, 132, 24490, 0, 0, 0, 2, 1, 64, 11),
(70042, 800, 24490, 0, 0, 0, 2, 1, 64, 11);
