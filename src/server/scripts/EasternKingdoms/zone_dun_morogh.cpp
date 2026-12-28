/*
* This file is part of the Pandaria 5.4.8 Project. See THANKS file for Copyright information
*
* This program is free software; you can redistribute it and/or modify it
* under the terms of the GNU General Public License as published by the
* Free Software Foundation; either version 2 of the License, or (at your
* option) any later version.
*
* This program is distributed in the hope that it will be useful, but WITHOUT
* ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
* FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
* more details.
*
* You should have received a copy of the GNU General Public License along
* with this program. If not, see <http://www.gnu.org/licenses/>.
*/

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "../AI/SmartScripts/SmartAI.h"
#include "Player.h"

// Frostmane Front: Kharanos Mountaineers and Frostmane Scouts fight each other as a standing battle,
// the same way Stormwind Infantry and Blackrock Battle Worgs do in Elwynn Forest. Neither side can
// bring the other below FRONT_HEALTH_FLOOR_PCT, so the battle never empties; damage from players
// (and their pets and bots) is untouched, so a player can step in and kill a scout for loot, XP and
// quest credit. Both keep their SmartAI abilities (Throw / Holy Strike / Devotion Aura).
namespace FrostmaneFront
{
    enum
    {
        NPC_FROSTMANE_SCOUT         = 41175,
        NPC_KHARANOS_MOUNTAINEER    = 41181,
    };

    // At 85% a scout still needs more than half its health from a player, so the player keeps full XP
    // (Creature::m_PlayerDamageReq is half the health it had when combat began).
    static constexpr int32 FRONT_HEALTH_FLOOR_PCT = 85;
    static constexpr float SEEK_RANGE             = 8.0f;
    static constexpr uint32 SEEK_MIN_MS           = 1000;
    static constexpr uint32 SEEK_MAX_MS           = 2000;
}

struct npc_frostmane_front_combatant : public SmartAI
{
    npc_frostmane_front_combatant(Creature* creature, uint32 foeEntry) : SmartAI(creature), _foeEntry(foeEntry) { }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (attacker && attacker->IsControlledByPlayer())
        {
            // A player joins in: drop the staged fight and face them.
            Unit* victim = me->GetVictim();
            if (!victim || !victim->IsControlledByPlayer())
            {
                me->GetThreatManager().ResetAllThreat();
                me->GetThreatManager().AddThreat(attacker, 1.0f);
                AttackStart(attacker);
            }
        }
        else if (attacker && attacker->GetEntry() == _foeEntry && me->HealthBelowPctDamaged(FrostmaneFront::FRONT_HEALTH_FLOOR_PCT, damage))
            damage = 0;

        SmartAI::DamageTaken(attacker, damage);
    }

protected:
    uint32 _foeEntry;
};

struct npc_frostmane_front_scout : public npc_frostmane_front_combatant
{
    npc_frostmane_front_scout(Creature* creature) : npc_frostmane_front_combatant(creature, FrostmaneFront::NPC_KHARANOS_MOUNTAINEER) { }
};

struct npc_frostmane_front_mountaineer : public npc_frostmane_front_combatant
{
    npc_frostmane_front_mountaineer(Creature* creature) : npc_frostmane_front_combatant(creature, FrostmaneFront::NPC_FROSTMANE_SCOUT)
    {
        _seekTimer = urand(FrostmaneFront::SEEK_MIN_MS, FrostmaneFront::SEEK_MAX_MS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_seekTimer <= diff)
        {
            _seekTimer = urand(FrostmaneFront::SEEK_MIN_MS, FrostmaneFront::SEEK_MAX_MS);
            if (me->IsAlive() && !me->IsInCombat() && !me->IsInEvadeMode())
                if (Creature* scout = FindScout())
                    AttackStart(scout);
        }
        else
            _seekTimer -= diff;

        SmartAI::UpdateAI(diff);
    }

private:
    // Nearest live scout that is not already busy with a player.
    Creature* FindScout() const
    {
        std::list<Creature*> scouts;
        me->GetCreatureListWithEntryInGrid(scouts, FrostmaneFront::NPC_FROSTMANE_SCOUT, FrostmaneFront::SEEK_RANGE);

        Creature* best = nullptr;
        float bestDist = 0.0f;
        for (Creature* scout : scouts)
        {
            if (!scout->IsAlive() || scout->IsInEvadeMode() || !me->IsValidAttackTarget(scout))
                continue;
            if (Unit* victim = scout->GetVictim())
                if (victim->IsControlledByPlayer())
                    continue;

            float dist = me->GetExactDist2d(scout);
            if (!best || dist < bestDist)
            {
                best = scout;
                bestDist = dist;
            }
        }
        return best;
    }

    uint32 _seekTimer;
};

// Ironforge Airfield: the Dark Iron assault on the airfield, staged like the Frostmane Front above. Guards and
// Mountaineers each stand about 4 yards from an Invader (or a Pyromancer) and Riflemen shoot from behind them.
// The defenders pick the fights, preferring an attacker nobody is fighting yet, so the pairs stay spread over the
// field; neither side can bring the other below AIRFIELD_HEALTH_FLOOR_PCT, and player damage is untouched.
namespace IronforgeAirfield
{
    enum
    {
        NPC_DUN_MOROGH_MOUNTAINEER  = 41897,
        NPC_DUN_MOROGH_RIFLEMAN     = 41898,
        NPC_DARK_IRON_PYROMANCER    = 41902,
        NPC_AIRFIELD_GUARD          = 41909,
        NPC_DARK_IRON_INVADER       = 41924,
    };

    // Same reasoning as FRONT_HEALTH_FLOOR_PCT: leaves a player enough health to earn the kill.
    static constexpr int32 AIRFIELD_HEALTH_FLOOR_PCT = 85;
    static constexpr float MELEE_SEEK_RANGE          = 8.0f;
    static constexpr float RIFLE_SEEK_RANGE          = 20.0f;
    static constexpr uint32 SEEK_MIN_MS              = 1000;
    static constexpr uint32 SEEK_MAX_MS              = 2000;

    static bool IsDefender(uint32 entry)
    {
        return entry == NPC_DUN_MOROGH_MOUNTAINEER || entry == NPC_DUN_MOROGH_RIFLEMAN || entry == NPC_AIRFIELD_GUARD;
    }

    static bool IsAttacker(uint32 entry)
    {
        return entry == NPC_DARK_IRON_INVADER || entry == NPC_DARK_IRON_PYROMANCER;
    }
}

struct npc_ironforge_airfield_combatant : public SmartAI
{
    npc_ironforge_airfield_combatant(Creature* creature) : SmartAI(creature) { }

    // Leave the staged foes to the defenders' search below: with the normal 20 yard aggro radius
    // everyone would pile onto the first fight.
    void MoveInLineOfSight(Unit* who) override
    {
        if (who && IsFoe(who))
            return;

        SmartAI::MoveInLineOfSight(who);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (attacker && attacker->IsControlledByPlayer())
        {
            // A player joins in: drop the staged fight and face them.
            Unit* victim = me->GetVictim();
            if (!victim || !victim->IsControlledByPlayer())
            {
                me->GetThreatManager().ResetAllThreat();
                me->GetThreatManager().AddThreat(attacker, 1.0f);
                AttackStart(attacker);
            }
        }
        else if (attacker && IsFoe(attacker) && me->HealthBelowPctDamaged(IronforgeAirfield::AIRFIELD_HEALTH_FLOOR_PCT, damage))
            damage = 0;

        SmartAI::DamageTaken(attacker, damage);
    }

protected:
    bool IsFoe(Unit const* who) const
    {
        if (who->GetTypeId() != TYPEID_UNIT || who->IsControlledByPlayer())
            return false;

        return IronforgeAirfield::IsDefender(me->GetEntry()) ? IronforgeAirfield::IsAttacker(who->GetEntry())
                                                             : IronforgeAirfield::IsDefender(who->GetEntry());
    }
};

struct npc_ironforge_airfield_attacker : public npc_ironforge_airfield_combatant
{
    npc_ironforge_airfield_attacker(Creature* creature) : npc_ironforge_airfield_combatant(creature) { }
};

struct npc_ironforge_airfield_defender : public npc_ironforge_airfield_combatant
{
    npc_ironforge_airfield_defender(Creature* creature) : npc_ironforge_airfield_combatant(creature)
    {
        _seekTimer = urand(IronforgeAirfield::SEEK_MIN_MS, IronforgeAirfield::SEEK_MAX_MS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_seekTimer <= diff)
        {
            _seekTimer = urand(IronforgeAirfield::SEEK_MIN_MS, IronforgeAirfield::SEEK_MAX_MS);
            if (me->IsAlive() && !me->IsInCombat() && !me->IsInEvadeMode())
                if (Creature* foe = FindFoe())
                    AttackStart(foe);
        }
        else
            _seekTimer -= diff;

        npc_ironforge_airfield_combatant::UpdateAI(diff);
    }

private:
    // Nearest live attacker, idle ones first, skipping those busy with a player.
    Creature* FindFoe() const
    {
        float range = me->GetEntry() == IronforgeAirfield::NPC_DUN_MOROGH_RIFLEMAN ? IronforgeAirfield::RIFLE_SEEK_RANGE : IronforgeAirfield::MELEE_SEEK_RANGE;

        Creature* best = nullptr;
        bool bestIdle = false;
        float bestDist = 0.0f;
        for (uint32 entry : { uint32(IronforgeAirfield::NPC_DARK_IRON_INVADER), uint32(IronforgeAirfield::NPC_DARK_IRON_PYROMANCER) })
        {
            std::list<Creature*> foes;
            me->GetCreatureListWithEntryInGrid(foes, entry, range);
            for (Creature* foe : foes)
            {
                if (!foe->IsAlive() || foe->IsInEvadeMode() || !me->IsValidAttackTarget(foe) || !me->IsWithinLOSInMap(foe))
                    continue;

                Unit* victim = foe->GetVictim();
                if (victim && victim->IsControlledByPlayer())
                    continue;

                bool idle = !victim;
                float dist = me->GetExactDist2d(foe);
                if (!best || (idle && !bestIdle) || (idle == bestIdle && dist < bestDist))
                {
                    best = foe;
                    bestIdle = idle;
                    bestDist = dist;
                }
            }
        }
        return best;
    }

    uint32 _seekTimer;
};

// The Ultrasafe Personnel Launcher (quest 25839): clicking the launcher seats the player through
// "Prepare for Launch!" (77424, a permanent control-vehicle aura), but nothing ever fired them, so they
// just sat in the seat until they left it. Fire them the way the quest describes: after a short wind-up,
// eject the passenger facing the launcher's heading (which points at Frostmane Retreat) and have them cast
// "Ultrasafe Personnel Launcher" (77393) on themselves. That spell carries the whole flight: a self
// knockback (120 up, 26 forward), the Gnomish VLD Parachute it triggers on the way down, and the quest
// credit. The spellclick quest credit in the launcher's smart_scripts still runs through SmartAI.
namespace UltrasafeLauncher
{
    enum
    {
        SPELL_ULTRASAFE_PERSONNEL_LAUNCHER = 77393,
    };

    static constexpr uint32 EJECT_DELAY_MS  = 1500; // wind-up in the seat before the jolt
    static constexpr uint32 LAUNCH_DELAY_MS = 400;  // let the transport-exit spline land before the knockback
}

struct npc_ultrasafe_personnel_launcher : public SmartAI
{
    npc_ultrasafe_personnel_launcher(Creature* creature) : SmartAI(creature) { }

    void PassengerBoarded(Unit* who, int8 seatId, bool apply) override
    {
        SmartAI::PassengerBoarded(who, seatId, apply);

        if (apply && who->GetTypeId() == TYPEID_PLAYER)
        {
            _passengerGUID = who->GetGUID();
            _ejectTimer = UltrasafeLauncher::EJECT_DELAY_MS;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ejectTimer)
        {
            if (_ejectTimer <= diff)
            {
                _ejectTimer = 0;
                Eject();
            }
            else
                _ejectTimer -= diff;
        }

        // Launches are tracked per player: a second player can board while the first is still being fired.
        for (auto itr = _pendingLaunches.begin(); itr != _pendingLaunches.end();)
        {
            if (itr->second <= diff)
            {
                Launch(itr->first);
                itr = _pendingLaunches.erase(itr);
            }
            else
            {
                itr->second -= diff;
                ++itr;
            }
        }

        SmartAI::UpdateAI(diff);
    }

private:
    void Eject()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _passengerGUID);
        _passengerGUID.Clear();
        if (!player || player->GetVehicleBase() != me)
            return;

        Position exitPos = me->GetPosition();
        player->SetOrientation(me->GetOrientation());
        player->ExitVehicle(&exitPos);
        _pendingLaunches[player->GetGUID()] = UltrasafeLauncher::LAUNCH_DELAY_MS;
    }

    void Launch(ObjectGuid guid)
    {
        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player || !player->IsAlive() || player->GetVehicle() || !player->IsWithinDist(me, 10.0f))
            return;

        // The knockback pushes along the caster's facing, so aim it down the launcher's heading.
        player->SetOrientation(me->GetOrientation());
        player->CastSpell(player, UltrasafeLauncher::SPELL_ULTRASAFE_PERSONNEL_LAUNCHER, true);
    }

    ObjectGuid _passengerGUID;
    uint32 _ejectTimer = 0;
    std::map<ObjectGuid, uint32> _pendingLaunches;
};

void AddSC_dun_morogh()
{
    RegisterCreatureAI(npc_frostmane_front_scout);
    RegisterCreatureAI(npc_frostmane_front_mountaineer);
    RegisterCreatureAI(npc_ironforge_airfield_attacker);
    RegisterCreatureAI(npc_ironforge_airfield_defender);
    RegisterCreatureAI(npc_ultrasafe_personnel_launcher);
}
