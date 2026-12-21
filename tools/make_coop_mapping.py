"""Turn HKMP's save-data.json into the shared-progression ("everyone gets it") co-op mapping.

Upstream HKMP full synchronisation shares the *world* (walls, levers, bosses, grubs, map) but keeps
items per player. This script flips item and item-location entries to server-wide sync so that one
player's pickup is given to everybody, while geo, shade, respawn and equipped charms stay personal.

Upstream also only accepts most world changes from the "scene host" (the first player in a room). That drops
progress whenever someone else opens a chest, rescues an NPC, opens a door or breaks a wall, so this script lets
anyone send those. Enemies and arena battles stay host-only, because the host runs them.

Usage: python make_coop_mapping.py <upstream save-data.json> <output save-data.json> [entity-registry.json]
"""
import json
import re
import sys

# PlayerData fields shared as an absolute value (last writer wins).
SHARED_ABSOLUTE = [
    # mask shards / vessel fragments (the completed mask/vessel itself is additive below)
    "heartPieces", "heartPieceMax", "vesselFragments", "vesselFragmentMax",
    # nail and spells
    "nailDamage", "nailSmithUpgrades", "honedNail",
    "hasSpell", "fireballLevel", "quakeLevel", "screamLevel",
    "hasNailArt", "hasCyclone", "hasDashSlash", "hasUpwardSlash", "hasAllNailArts",
    # abilities and key items
    "hasDreamNail", "hasDreamGate", "dreamNailUpgraded",
    "hasDash", "hasWalljump", "hasSuperDash", "hasShadowDash", "hasAcidArmour", "hasDoubleJump",
    "hasLantern", "hasTramPass", "hasQuill", "hasJournal", "hasHuntersMark", "hasGodfinder",
    "hasCityKey", "hasSlykey", "gaveSlykey", "hasWhiteKey", "usedWhiteKey", "hasWaterwaysKey",
    "hasSpaKey", "hasLoveKey", "hasKingsBrand", "hasXunFlower",
    "xunFlowerBroken", "xunFlowerBrokeTimes", "xunRewardGiven",
    "foundTrinket1", "foundTrinket2", "foundTrinket3", "foundTrinket4",
    # one-time item sources, so nothing can be claimed or bought twice
    "notchShroomOgres", "notchFogCanyon", "gotLurkerKey", "gotGrimmNotch", "vesselFragStagNest",
    "gotSlyCharm", "slyShellFrag1", "slyShellFrag2", "slyShellFrag3", "slyShellFrag4",
    "slyVesselFrag1", "slyVesselFrag2", "slySimpleKey", "slyRancidEgg",
    "salubraNotch1", "salubraNotch2", "salubraNotch3", "salubraNotch4", "salubraBlessing",
    "dreamReward1", "dreamReward2", "dreamReward3", "dreamReward4", "dreamReward5", "dreamReward5b",
    "dreamReward6", "dreamReward7", "dreamReward8", "dreamReward9", "completedRGDreamPlant",
    "tukDungEgg", "fountainVesselSummoned",
    "grubRewards", "finalGrubRewardCollected", "fatGrubKing",
    "falseKnightOrbsCollected", "mageLordOrbsCollected", "infectedKnightOrbsCollected",
    "whiteDefenderOrbsCollected", "greyPrinceOrbsCollected",
    "colosseumBronzeOpened", "colosseumBronzeCompleted", "colosseumSilverOpened",
    "colosseumSilverCompleted", "colosseumGoldOpened", "colosseumGoldCompleted",
    # charms (ownership is shared, what each player equips is not)
    "hasCharm", "charmsOwned",
    "fragileHealth_unbreakable", "fragileGreed_unbreakable", "fragileStrength_unbreakable",
    "gaveFragileHeart", "gaveFragileGreed", "gaveFragileStrength",
    "pooedFragileHeart", "pooedFragileGreed", "pooedFragileStrength",
    "gotQueenFragment", "gotKingFragment", "royalCharmState",
    # maps, pins and markers (one shared map)
    "hasMap", "mapDirtmouth", "mapCrossroads", "mapGreenpath", "mapFogCanyon", "mapRoyalGardens",
    "mapFungalWastes", "mapCity", "mapWaterways", "mapMines", "mapDeepnest", "mapCliffs",
    "mapOutskirts", "mapRestingGrounds", "mapAbyss",
    "hasPin", "hasPinBench", "hasPinCocoon", "hasPinDreamPlant", "hasPinGuardian", "hasPinBlackEgg",
    "hasPinShop", "hasPinSpa", "hasPinStag", "hasPinTram", "hasPinGhost", "hasPinGrub",
    "hasMarker", "hasMarker_r", "hasMarker_b", "hasMarker_y", "hasMarker_w",
    "spareMarkers_r", "spareMarkers_b", "spareMarkers_y", "spareMarkers_w",
    "placedMarkers_r", "placedMarkers_b", "placedMarkers_y", "placedMarkers_w",
    # tram doors
    "openedTramLower", "openedTramRestingGrounds",
    # more items and item-like progress that upstream only took from the scene host
    "hasMenderKey", "gotShadeCharm", "gotBrummsFlame", "flamesCollected", "grimmChildLevel", "grubsCollected",
] + [f"gotCharm_{i}" for i in range(1, 41)]

# PlayerData counters shared as deltas, so simultaneous pickups by two players both count.
SHARED_ADDITIVE = [
    "maxHealthBase", "MPReserveMax", "charmSlots",
    "ore", "simpleKeys", "rancidEggs", "dreamOrbs", "dreamOrbsSpent",
    "trinket1", "trinket2", "trinket3", "trinket4",
    "fountainGeo",
]

# Server-wide PlayerData flags that record one-time progress (doors, rescues, shops, stations, bosses). Upstream
# only accepts them from the scene host; whoever triggers them is allowed to send them here.
PROGRESS_FLAG = re.compile(
    r"^(has|got|gave|given|opened|unlocked|rescued|defeated|collected|purchased|bought|destroyed|met|saved|freed)"
    r"|Unlocked|Opened|Rescued|Defeated|Collected|Given|Lit$|Awoken|awoken|Departed|Broken|broken|Pinned|Open|Door"
    r"|Unlock|Cage"
)
# Kill counts and journal entries happen where the enemy dies, which is always the scene host.
HOST_ONLY_FLAG = re.compile(r"^(killed|kills|newData)")
# Walls, switches and world events that a player triggers but whose names don't follow the pattern above.
PROGRESS_EXTRA = [
    "brokeMinersWall", "deepnest26b_switch", "restingGroundsCryptWall", "crossroadsMawlekWall", "outskirtsWall",
    "bathHouseWall", "deepnestWall", "waterwaysGate", "abyssLighthouse", "whitePalaceOrb_1", "whitePalaceOrb_2",
    "whitePalaceOrb_3", "whitePalace05_lever", "summonedMonomon", "completedQuakeArea", "oneWayArchive",
    "shamanPillar", "hornheadVinePlat", "waterwaysAcidDrained", "brummBrokeBrazier", "extendedGramophone",
    "cityBridge1", "cityBridge2", "deepnestBridgeCollapsed", "allBelieverTabletsDestroyed", "blueRoomActivated",
    "foughtGrimm", "zoteStatueWallBroken",
]

# Persistent bools (scene objects) that are item pickups: shared, and sendable by whoever picks them up.
ITEM_LOCATION = re.compile(
    r"^(Shiny Item.*|Shiny|Heart Piece.*|Vessel Fragment.*|Dream Plant Orb.*|Dream Plant|Reward \d+|"
    r"Poo (Heart|Greed|Strength)|Battle Scene Ore)$"
)
# Persistent bools that stay host-only: arena battles (the host runs them, a client's copy could end early).
HOST_ONLY_OBJECT = re.compile(r"^(Battle Scene|Battle Control)")


def base_name(object_id):
    """'Zombie Runner (2)', 'Zombie Runner 2' and 'Zombie Runner(Clone)' all become 'Zombie Runner'."""
    name = re.sub(r"\(Clone\)$", "", object_id).strip()
    name = re.sub(r"\s*\(\d+\)$", "", name)
    return re.sub(r"\s+\d+$", "", name)


def main(src, dst, registry=None):
    with open(src, encoding="utf-8-sig") as f:
        data = json.load(f)

    # Objects that HKMP syncs as entities (enemies, battle gates...) are run by the scene host.
    entity_names = set()
    if registry:
        with open(registry, encoding="utf-8-sig") as f:
            entity_names = {entry["base_object_name"] for entry in json.load(f)}

    pd = data["playerData"]
    changed = 0
    for name in SHARED_ABSOLUTE + SHARED_ADDITIVE:
        props = pd.get(name)
        if props is None:
            raise SystemExit(f"field not in mapping: {name}")
        props["Sync"] = True
        props["SyncType"] = "Server"
        props["IgnoreSceneHost"] = True
        if name in SHARED_ADDITIVE:
            props["Additive"] = True
        else:
            props.pop("Additive", None)
        changed += 1

    progress = 0
    for name, props in pd.items():
        if props.get("SyncType") != "Server" or props.get("IgnoreSceneHost") or not props.get("Sync"):
            continue
        is_flag = props.get("VarType") == "System.Boolean" and PROGRESS_FLAG.search(name) and not HOST_ONLY_FLAG.search(name)
        # Additive counters and lists (stag stations, dreamers, visited/mapped rooms, rescued grubs...) are merged by
        # the server, so they are safe to take from anyone.
        is_merged = props.get("Additive") and not HOST_ONLY_FLAG.search(name)
        if is_flag or is_merged or name in PROGRESS_EXTRA:
            props["IgnoreSceneHost"] = True
            progress += 1

    locations = 0
    world_objects = 0
    for entry in data["persistentBoolItems"]:
        object_id = entry["Key"]["id"]
        value = entry["Value"]
        if ITEM_LOCATION.match(object_id):
            value["Sync"] = True
            value["SyncType"] = "Server"
            value["IgnoreSceneHost"] = True
            locations += 1
        elif (value.get("Sync") and value.get("SyncType") == "Server" and not value.get("IgnoreSceneHost")
              and not HOST_ONLY_OBJECT.match(object_id) and base_name(object_id) not in entity_names):
            # chests, grub jars, cocoons, levers, walls, floors, doors, dream-nail ghosts...
            value["IgnoreSceneHost"] = True
            world_objects += 1

    # Same layout as upstream (4-space indent, LF, trailing newline) so the git diff only shows real changes.
    text = json.dumps(data, indent=4, ensure_ascii=False) + "\n"
    with open(dst, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(f"shared {changed} player data fields and {locations} item locations, "
          f"let anyone send {progress} progress flags and {world_objects} world objects -> {dst}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None)
