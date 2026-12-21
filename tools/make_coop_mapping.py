"""Turn HKMP's save-data.json into the shared-progression ("everyone gets it") co-op mapping.

Upstream HKMP full synchronisation shares the *world* (walls, levers, bosses, grubs, map) but keeps
items per player. This script flips item and item-location entries to server-wide sync so that one
player's pickup is given to everybody, while geo, shade, respawn and equipped charms stay personal.

Usage: python make_coop_mapping.py <upstream save-data.json> <output save-data.json>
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
] + [f"gotCharm_{i}" for i in range(1, 41)]

# PlayerData counters shared as deltas, so simultaneous pickups by two players both count.
SHARED_ADDITIVE = [
    "maxHealthBase", "MPReserveMax", "charmSlots",
    "ore", "simpleKeys", "rancidEggs", "dreamOrbs", "dreamOrbsSpent",
    "trinket1", "trinket2", "trinket3", "trinket4",
    "fountainGeo",
]

# Persistent bools (scene objects) that are item pickups: shared, and sendable by whoever picks them up.
ITEM_LOCATION = re.compile(
    r"^(Shiny Item.*|Shiny|Heart Piece.*|Vessel Fragment.*|Dream Plant Orb.*|Dream Plant|Reward \d+|"
    r"Poo (Heart|Greed|Strength)|Battle Scene Ore)$"
)


def main(src, dst):
    with open(src, encoding="utf-8-sig") as f:
        data = json.load(f)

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

    locations = 0
    for entry in data["persistentBoolItems"]:
        if ITEM_LOCATION.match(entry["Key"]["id"]):
            entry["Value"]["Sync"] = True
            entry["Value"]["SyncType"] = "Server"
            entry["Value"]["IgnoreSceneHost"] = True
            locations += 1

    # Same layout as upstream (4-space indent, LF, trailing newline) so the git diff only shows real changes.
    text = json.dumps(data, indent=4, ensure_ascii=False) + "\n"
    with open(dst, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(f"shared {changed} player data fields and {locations} item locations -> {dst}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
