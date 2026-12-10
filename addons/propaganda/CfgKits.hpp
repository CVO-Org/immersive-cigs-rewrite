// Kits (cigs_propaganda_fnc_getKits): a player gets every class here (and in the mission's description.ext under
// class cigs_propaganda) whose condition is true or whose uids[] has their UID, topped up after the mission start
// and each respawn. Across kits the highest quantity of an item wins.
//   condition = "...";  // optional, SQF returning a bool, _player is the player
//   uids[] = {"..."};   // optional, Steam IDs
//   items[] = {"..."};  // flat list, a classname listed twice means two; items that aren't loaded are left out
//   branded[] = {"text or $STR_ key", "picture path", "CfgSounds class"};  // optional: hint and sound when items were given
class ADDON {
    class cvo_member {
        condition = QUOTE(missionNamespace getVariable [ARR_2(QQGVAR(cvo),false)]);
        items[] = {
            "CVO_SpraypaintBlack",
            "CVO_SpraypaintRed",
            "cigs_voron_cigpack",
            "cigs_voron_cigpack"
        };
        branded[] = { CSTRING(carePackage), QPATHTOF(data\cvo_stencil_white_ca.paa), "cvo_raven_caw" };
    };

    // the members' lighter: the brass raven Zippo. Not for Zorn, who carries the black one (kits merge, so his UID is
    // left out here rather than taken away in his own kit)
    class cvo_member_lighter {
        condition = "(missionNamespace getVariable ['cigs_propaganda_cvo', false]) && { getPlayerUID _player isNotEqualTo '76561197970306509' }";
        items[] = {
            "cigs_lighter_zippo_raven_brass"
        };
    };

    // personal extras, on top of the member kit
    class zorn {
        uids[] = { "76561197970306509" };
        items[] = {
            "ACE_wirecutter",
            "CVO_SpraypaintWhite",
            "cigs_lighter_zippo_raven_black"
        };
    };
};
