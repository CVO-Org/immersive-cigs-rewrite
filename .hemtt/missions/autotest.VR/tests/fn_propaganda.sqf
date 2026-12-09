/*
* Author: Zorn
* Propaganda addon: membership flag and date check, kits from config, merging (highest quantity wins), what a unit
* lacks (full magazines only), and a fill run on the player. About 5 seconds; the player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["propaganda"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Config: kits, stencils, spray cans", {
        if (!isClass (configFile >> "CfgPatches" >> "cigs_propaganda")) exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        private _kits = "true" configClasses (configFile >> "cigs_propaganda");
        ["kit cvo_member", isClass (configFile >> "cigs_propaganda" >> "cvo_member")] call autotest_fnc_check;
        private _noItems = _kits select { getArray (_x >> "items") isEqualTo [] };
        ["every kit has items", _noItems apply { configName _x }, []] call autotest_fnc_checkEqual;
        private _noMatch = _kits select { getText (_x >> "condition") isEqualTo "" && { getArray (_x >> "uids") isEqualTo [] } };
        ["every kit has a condition or uids", _noMatch apply { configName _x }, []] call autotest_fnc_checkEqual;
        {
            private _tag = configFile >> "ACE_Tags" >> _x;
            private _condition = compile getText (_tag >> "condition");
            [format ["%1: condition returns a bool", _x], ([objNull, objNull] call _condition) isEqualType true] call autotest_fnc_check;
            [format ["%1: spray can %2", _x, getText (_tag >> "requiredItem")], isClass (configFile >> "CfgWeapons" >> getText (_tag >> "requiredItem"))] call autotest_fnc_check;
        } forEach ["cvo_stencil_black", "cvo_stencil_white", "cvo_stencil_red"];
        ["spray can name from the stringtable", getText (configFile >> "CfgWeapons" >> "CVO_SpraypaintRed" >> "displayName") != "", true] call autotest_fnc_checkEqual;
    }],

    ["daysSince: dates to days", {
        if (isNil "cigs_propaganda_fnc_daysSince") exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        ["same day", [[2026,12,8,10,0,0,0], [2026,12,8,23,0,0,0]] call cigs_propaganda_fnc_daysSince, 0] call autotest_fnc_checkEqual;
        ["in one year", [[2026,1,1], [2026,12,8]] call cigs_propaganda_fnc_daysSince, 341] call autotest_fnc_checkEqual;
        ["over a leap day", [[2024,2,28], [2024,3,1]] call cigs_propaganda_fnc_daysSince, 2] call autotest_fnc_checkEqual;
        ["over the new year", [[2025,12,31], [2026,1,1]] call cigs_propaganda_fnc_daysSince, 1] call autotest_fnc_checkEqual;
        ["future date: negative", [[2026,12,10], [2026,12,8]] call cigs_propaganda_fnc_daysSince, -2] call autotest_fnc_checkEqual;
        ["not a date", [[]] call cigs_propaganda_fnc_daysSince, -1e6] call autotest_fnc_checkEqual;
        ["a bool (the old flag)", [true] call cigs_propaganda_fnc_daysSince, -1e6] call autotest_fnc_checkEqual;
        ["month 13", [[2026,13,1], [2026,12,8]] call cigs_propaganda_fnc_daysSince, -1e6] call autotest_fnc_checkEqual;
        ["today from systemTimeUTC", [systemTimeUTC] call cigs_propaganda_fnc_daysSince, 0] call autotest_fnc_checkEqual;
    }],

    ["mergeKits: flat lists to pairs, highest quantity wins", {
        if (isNil "cigs_propaganda_fnc_mergeKits") exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        ["one kit", [[["cigs_lighter_zippo", "cigs_voron_cigpack", "cigs_voron_cigpack"]]] call cigs_propaganda_fnc_mergeKits,
            [["cigs_lighter_zippo", 1], ["cigs_voron_cigpack", 2]]] call autotest_fnc_checkEqual;
        ["two kits: 3 and 2 make 3", [[
            ["cigs_voron_cigpack", "cigs_voron_cigpack", "cigs_voron_cigpack"],
            ["cigs_voron_cigpack", "cigs_voron_cigpack", "cigs_lighter_zippo"]
        ]] call cigs_propaganda_fnc_mergeKits, [["cigs_voron_cigpack", 3], ["cigs_lighter_zippo", 1]]] call autotest_fnc_checkEqual;
        ["items that aren't loaded are left out", [[["cigs_lighter_zippo", "not_a_real_item_xyz"]]] call cigs_propaganda_fnc_mergeKits,
            [["cigs_lighter_zippo", 1]]] call autotest_fnc_checkEqual;
        ["no kits", [[]] call cigs_propaganda_fnc_mergeKits, []] call autotest_fnc_checkEqual;
    }],

    ["isMember and getKits follow the flag", {
        if (isNil "cigs_propaganda_fnc_isMember") exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        waitUntil { !isNull player };
        private _was = missionNamespace getVariable ["cigs_propaganda_cvo", false];

        missionNamespace setVariable ["cigs_propaganda_cvo", true];
        ["member with the flag", [player] call cigs_propaganda_fnc_isMember] call autotest_fnc_check;
        ["another unit is never a member", !([objNull] call cigs_propaganda_fnc_isMember)] call autotest_fnc_check;
        ([player] call cigs_propaganda_fnc_getKits) params ["_items", "_branding"];
        ["member kit: 2 Voron packs", _items select { _x select 0 == "cigs_voron_cigpack" } apply { _x select 1 }, [2]] call autotest_fnc_checkEqual;
        ["member kit: branded", count _branding, 3] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["cigs_propaganda_cvo", false];
        ["no member without the flag", !([player] call cigs_propaganda_fnc_isMember)] call autotest_fnc_check;
        ([player] call cigs_propaganda_fnc_getKits) params ["_items2"];
        ["no member kit without the flag", (_items2 select { _x select 0 == "CVO_SpraypaintBlack" }), []] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["cigs_propaganda_cvo", _was];
    }],

    ["missingItems and a fill run on the player", {
        if (isNil "cigs_propaganda_fnc_fillKit") exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        waitUntil { !isNull player };
        private _loadout = getUnitLoadout player;
        private _kitWas = cigs_propaganda_kit;
        private _runWas = cigs_propaganda_fillRun;

        removeAllItems player;
        removeAllAssignedItems player;
        removeBackpack player;
        removeVest player;
        { player removeMagazine _x } forEach magazines player;
        if (uniform player isEqualTo "") then { player forceAddUniform "U_B_CombatUniform_mcam" };

        private _count = { params ["_class"]; { _x == _class } count (magazines player + items player) };

        player addMagazine ["cigs_voron_cigpack", getNumber (configFile >> "CfgMagazines" >> "cigs_voron_cigpack" >> "count")];
        player addMagazine ["cigs_voron_cigpack", 5];
        player addItem "CVO_SpraypaintRed";
        private _kit = [["cigs_voron_cigpack", 2], ["cigs_lighter_zippo", 1], ["CVO_SpraypaintRed", 1]];
        ["lacks one pack (the half one doesn't count) and the lighter", [player, _kit] call cigs_propaganda_fnc_missingItems,
            ["cigs_voron_cigpack", "cigs_lighter_zippo"]] call autotest_fnc_checkEqual;

        // a stale run does nothing
        cigs_propaganda_kit = [_kit, []];
        cigs_propaganda_fillRun = _runWas + 10;
        [player, _runWas + 9] call cigs_propaganda_fnc_fillKit;
        uiSleep 1;
        ["stale run: nothing added", ["cigs_lighter_zippo"] call _count, 0] call autotest_fnc_checkEqual;

        [player, cigs_propaganda_fillRun] call cigs_propaganda_fnc_fillKit;
        [{ (["cigs_lighter_zippo"] call _count) == 1 }, 3] call autotest_fnc_waitFor;
        ["filled: the lighter", ["cigs_lighter_zippo"] call _count, 1] call autotest_fnc_checkEqual;
        ["filled: 3 packs (2 full, the half one kept)", ["cigs_voron_cigpack"] call _count, 3] call autotest_fnc_checkEqual;
        ["filled: still one spray can", ["CVO_SpraypaintRed"] call _count, 1] call autotest_fnc_checkEqual;
        ["nothing missing now", [player, _kit] call cigs_propaganda_fnc_missingItems, []] call autotest_fnc_checkEqual;

        cigs_propaganda_kit = _kitWas;
        cigs_propaganda_fillRun = _runWas;
        player setUnitLoadout _loadout;
    }]
]
