-- Darkmoon Faire: carousel (gameobject 216666, guid 547289) is drawn twice - flickering floor.
-- Cause: 216666 is GAMEOBJECT_TYPE_TRANSPORT, so ObjectMgr::LoadGameobjects registers guid 547289 as a local
--   transport (TransportMgr::SpawnLocalTransports creates the turning carousel that carries the seats when map 974
--   is created). The same guid is also linked to game event 75, so GameEventMgr::GameEventSpawn spawns a second,
--   plain GameObject copy (allowed by the 216666 exception in GameObject::Create) on top of it.
-- Fix: drop the event link; the local transport spawn is the only copy. Darkmoon Island (974) is only reachable
--   while the faire runs, so the carousel needs no event gate.
-- Rollback:
--   INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (75,547289);

DELETE FROM `game_event_gameobject` WHERE `guid`=547289 AND `eventEntry`=75;
