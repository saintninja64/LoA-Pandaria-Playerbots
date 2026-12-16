-- Brewfest: spawn the festival-ground leftovers outside Ironforge and Orgrimmar only during Brewfest.
-- Cause: these gameobjects had no game_event_gameobject row, so they stood all year:
--   Dark Iron Mole Machine Wreckage 189989 (Dun Morogh) / 189990 (Durotar), which offers the
--     Brewfest quest "This One Time, When I Was Drunk...";
--   the MoP Brewfest pandaren brew stand: Pandaren Tent 209654, Pandaren Brew 211694,
--     Pandaren Kitchen Table 221481, PA Mug Bamboo 06 221482.
-- Fix: link them to Brewfest (event 26), like the NPCs around them.
--
-- Also: floating mining pick near the Brewfest grounds (Dun Morogh 53.5, 38.2 and the other delivery points).
-- Cause: the invisible marker NPC [DND] Brewfest Delivery Bunny (24337) had default equipment 1 = item 1910
--   (the Kobold Miner's pick). The bunny is invisible, so only the pick showed, floating in the air.
-- Fix: remove its equipment.
-- Needs a worldserver restart.

SET @BREWFEST := 26;

DELETE FROM `game_event_gameobject` WHERE `guid` IN (
    216204, 542449, 542688, 542689, 542691, 542694, 542695, 542697, 543325, 543326, 543328, 543330,
    216205, 542448, 542690, 542692, 542693, 542696, 542698, 542699, 543324, 543327, 543329, 543331);

INSERT INTO `game_event_gameobject` (`eventEntry`, `guid`) VALUES
-- Dun Morogh (Ironforge Brewfest grounds)
(@BREWFEST, 216204), -- Dark Iron Mole Machine Wreckage
(@BREWFEST, 542449), -- Pandaren Tent
(@BREWFEST, 542688), (@BREWFEST, 542689), (@BREWFEST, 542691),
(@BREWFEST, 542694), (@BREWFEST, 542695), (@BREWFEST, 542697), -- Pandaren Brew
(@BREWFEST, 543325), -- Pandaren Kitchen Table
(@BREWFEST, 543326), (@BREWFEST, 543328), (@BREWFEST, 543330), -- PA Mug Bamboo 06
-- Durotar (Orgrimmar Brewfest grounds)
(@BREWFEST, 216205), -- Dark Iron Mole Machine Wreckage
(@BREWFEST, 542448), -- Pandaren Tent
(@BREWFEST, 542690), (@BREWFEST, 542692), (@BREWFEST, 542693),
(@BREWFEST, 542696), (@BREWFEST, 542698), (@BREWFEST, 542699), -- Pandaren Brew
(@BREWFEST, 543324), -- Pandaren Kitchen Table
(@BREWFEST, 543327), (@BREWFEST, 543329), (@BREWFEST, 543331); -- PA Mug Bamboo 06

-- [DND] Brewfest Delivery Bunny: no weapon on an invisible marker
DELETE FROM `creature_equip_template` WHERE `CreatureID` = 24337;
UPDATE `creature` SET `equipment_id` = 0 WHERE `id` = 24337;
