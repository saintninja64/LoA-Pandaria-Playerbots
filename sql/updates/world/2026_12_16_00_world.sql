-- City commoners: offer each holiday's intro quest only during that holiday.
-- Cause: the commoners (Human/Dwarf/Gnome/Night Elf/Draenei 18927 19148 19171 19172 19173, Orc/Troll/Tauren/Undead/
--   Blood Elf 19169 19175 19176 19177 19178, Goblin 20102) are spawned by every holiday (game_event_creature), but
--   creature_queststarter gave them the intro quests of ALL holidays permanently. So whenever any holiday was on
--   (e.g. Feast of Winter Veil), they offered Costumed Orphan Matron, Brewfest!, The Master of Summer Lore,
--   Spring Collectors and Pilgrim's Bounty at once. The Brewfest rows of game_event_creature_quest also pointed
--   at event 24 (an Orgrimmar wolf attack) instead of Brewfest (26).
-- Fix: drop those permanent starter rows and give each quest to the commoners through its own event:
--   Hallow's End (12):   11356 Costumed Orphan Matron (A) / 11357 Masked Orphan Matron (H)
--   Brewfest (26):       11441 Brewfest! (A) / 11446 Brewfest! (H)
--   Midsummer (1):       11970 The Master of Summer Lore (A) / 11971 The Spinner of Summer Tales (H)
--   Noblegarden (9):     13484 Spring Collectors (A) / 13483 Spring Gatherers (H)
--   Pilgrim's Bounty (41): 14022 Pilgrim's Bounty (A) / 14036 Pilgrim's Bounty (H)
-- "A Season for Celebration" (29074/29400) is offered during every holiday and is left as it is.
-- Needs a worldserver restart.

SET @QUESTS := '11356,11357,11441,11446,11970,11971,13483,13484,14022,14036';

DELETE FROM `creature_queststarter`
WHERE `id` IN (18927,19148,19171,19172,19173,19169,19175,19176,19177,19178,20102)
  AND FIND_IN_SET(`quest`, @QUESTS);

DELETE FROM `game_event_creature_quest`
WHERE `id` IN (18927,19148,19171,19172,19173,19169,19175,19176,19177,19178,20102)
  AND FIND_IN_SET(`quest`, @QUESTS);

INSERT INTO `game_event_creature_quest` (`eventEntry`, `id`, `quest`) VALUES
-- Alliance commoners
(12,18927,11356),(26,18927,11441),(1,18927,11970),(9,18927,13484),(41,18927,14022),
(12,19148,11356),(26,19148,11441),(1,19148,11970),(9,19148,13484),(41,19148,14022),
(12,19171,11356),(26,19171,11441),(1,19171,11970),(9,19171,13484),(41,19171,14022),
(12,19172,11356),(26,19172,11441),(1,19172,11970),(9,19172,13484),(41,19172,14022),
(12,19173,11356),(26,19173,11441),(1,19173,11970),(9,19173,13484),(41,19173,14022),
-- Horde commoners
(12,19169,11357),(26,19169,11446),(1,19169,11971),(9,19169,13483),(41,19169,14036),
(12,19175,11357),(26,19175,11446),(1,19175,11971),(9,19175,13483),(41,19175,14036),
(12,19176,11357),(26,19176,11446),(1,19176,11971),(9,19176,13483),(41,19176,14036),
(12,19177,11357),(26,19177,11446),(1,19177,11971),(9,19177,13483),(41,19177,14036),
(12,19178,11357),(26,19178,11446),(1,19178,11971),(9,19178,13483),(41,19178,14036),
-- Goblin commoner (Booty Bay etc.): both factions
(12,20102,11356),(26,20102,11441),(1,20102,11970),(9,20102,13484),(41,20102,14022),
(12,20102,11357),(26,20102,11446),(1,20102,11971),(9,20102,13483),(41,20102,14036);
