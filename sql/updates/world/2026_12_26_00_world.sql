-- Feast of Winter Veil: presents under the trees in Ironforge and Orgrimmar.
-- Cause: the openable presents belong to their own event, "Winter Veil: Gifts" (49), whose end_time was
--   2020-12-30, so it never started again. The decorations belong to Feast of Winter Veil (2) and still showed.
-- Fix:
--   * run event 49 every year from Dec 25 for 8 days (length 11700 minutes, unchanged);
--   * Winter Veil Gift (187236): the event offered the older quest 28878, which this present cannot complete.
--     Offer the 5.4 quest 33252 (Crashin' Thrashin' Flyer Controller) instead, and make it yearly like the others;
--   * scale quest 33252 to the player's level like the other presents (it was fixed at level 10, so characters
--     above level 14 saw no "!" over the present);
--   * drop the permanent starter rows that duplicate the event's own, which would list each quest twice.
-- Needs a worldserver restart.

UPDATE `game_event` SET `start_time` = '2026-12-25 05:00:00', `end_time` = '2035-12-31 23:59:59' WHERE `eventEntry` = 49;

DELETE FROM `game_event_gameobject_quest` WHERE `id` = 187236 AND `quest` IN (28878, 33252);
INSERT INTO `game_event_gameobject_quest` (`eventEntry`, `id`, `quest`) VALUES
(49, 187236, 33252);

DELETE FROM `game_event_seasonal_questrelation` WHERE `questId` = 33252;
INSERT INTO `game_event_seasonal_questrelation` (`questId`, `eventEntry`) VALUES
(33252, 49);

DELETE FROM `gameobject_queststarter` WHERE (`id`, `quest`) IN
((180743, 8744), (180746, 8788), (180747, 8768), (180748, 8769), (180793, 8803), (187236, 33252));

UPDATE `quest_template` SET `QuestLevel` = -1 WHERE `ID` = 33252;
