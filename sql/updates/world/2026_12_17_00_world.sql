-- Teo Hammerstorm (37115, shaman trainer in Coldridge Valley): no duplicate totems.
-- Cause: he already stands among four permanent totem spawns (Windfury, Tremor, Flametongue,
--   Elemental Resistance; creature guids 373409-373412, from retail data), and the PR 15 abilities
--   port (2026_10_29_987_abilities_004_...) also made him cast Windfury, Elemental Resistance and
--   Flametongue Totem every 2 minutes out of combat, stacking a second set on top.
-- Fix: drop that casting script; the static totems stay.
-- Needs a worldserver restart (or .reload smart_scripts).

DELETE FROM `smart_scripts` WHERE `entryorguid` = 37115 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 37115 AND `AIName` = 'SmartAI';
