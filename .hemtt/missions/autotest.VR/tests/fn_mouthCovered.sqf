/*
* Author: Zorn
* Headgear that covers the mouth (#429): cigs_coversMouth on the vanilla classes, no smoking or sucking under it, a
* cigarette from the pack goes into the inventory, smoking stops when such a helmet goes on, AI don't start.
* Uses the player and one AI unit; the player's headgear, facewear and NVG are restored. About 30 seconds.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["mouthCovered"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define COVERED "H_PilotHelmetFighter_B"
#define FREE    "H_HelmetB"

[
    ["Config: the flag on the vanilla classes", {
        private _flag = { params ["_class"]; getNumber (configFile >> "CfgWeapons" >> _class >> "cigs_coversMouth") };

        {
            _x params ["_class", "_expected"];
            [format ["%1 = %2", _class, _expected], [_class] call _flag, _expected] call autotest_fnc_checkEqual;
        } forEach [
            [COVERED, 1],                       // oxygen mask
            ["H_PilotHelmetFighter_I_E", 1],    // inherits it through H_PilotHelmetFighter_O
            ["H_HelmetO_ViperSP_ghex_F", 1],
            ["H_ShemagOpen_tan", 1],
            ["H_HelmetCrew_O_ghex_F", 1],
            ["H_HelmetCrew_I", 0],              // inherits from H_HelmetCrew_B, set back to 0
            ["H_HelmetCrew_I_E", 0],
            [FREE, 0],                          // the parent of most flagged classes stays free
            ["HelmetBase", 0],
            ["H_Cap_red", 0]
        ];

        // every class in the subaddon is a real headgear item (a typo would make a new, empty class)
        private _flagged = "isNumber (_x >> 'cigs_coversMouth')" configClasses (configFile >> "CfgWeapons");
        private _notHeadgear = _flagged select { getNumber (_x >> "ItemInfo" >> "type") != 605 } apply { configName _x };
        ["every flagged class is headgear", _notHeadgear, []] call autotest_fnc_checkEqual;
    }],

    ["Player: no smoking or sucking under a covering helmet", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };

        private _unit = player;
        private _saved = [headgear _unit, goggles _unit, hmd _unit];
        removeHeadgear _unit;
        removeGoggles _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        _unit setVariable ["cigs_isConsuming", false, true];

        _unit addGoggles "cigs_morley_cig0";
        ["no headgear: mouth free", [_unit] call cigs_core_fnc_isMouthCovered, false] call autotest_fnc_checkEqual;
        ["no headgear: can smoke", [_unit] call cigs_core_fnc_canStartSmoking, true] call autotest_fnc_checkEqual;

        _unit addHeadgear FREE;
        ["open helmet: can smoke", [_unit] call cigs_core_fnc_canStartSmoking, true] call autotest_fnc_checkEqual;

        _unit addHeadgear COVERED;
        ["pilot helmet: mouth covered", [_unit] call cigs_core_fnc_isMouthCovered, true] call autotest_fnc_checkEqual;
        ["pilot helmet: can't smoke", [_unit] call cigs_core_fnc_canStartSmoking, false] call autotest_fnc_checkEqual;

        removeGoggles _unit;
        _unit addGoggles "cigs_crayons_crayon_black";
        ["pilot helmet: can't suck a crayon", [_unit] call cigs_core_fnc_canStartSucking, false] call autotest_fnc_checkEqual;

        // restore
        removeGoggles _unit;
        removeHeadgear _unit;
        _saved params ["_headgear", "_goggles", "_hmd"];
        if (_headgear isNotEqualTo "") then { _unit addHeadgear _headgear };
        if (_goggles isNotEqualTo "") then { _unit addGoggles _goggles };
        if (_hmd isNotEqualTo "") then { _unit linkItem _hmd };
    }],

    ["Player: a cigarette from the pack goes into the inventory, not the mouth", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };

        private _unit = player;
        private _saved = [headgear _unit, goggles _unit, hmd _unit];
        private _addedUniform = false;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam"; _addedUniform = true };
        removeGoggles _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        _unit addHeadgear COVERED;

        private _cig = "cigs_morley_cig0";
        _unit removeItems _cig;
        _unit addMagazine "cigs_morley_cigpack";
        [_unit, "cigs_morley_cigpack"] call cigs_core_fnc_takeFromPack;     // as the ACE action does it, without a slot

        ["mouth slots stay empty", [goggles _unit, hmd _unit], ["", ""]] call autotest_fnc_checkEqual;
        ["the cigarette is in the inventory", { _x isEqualTo _cig } count items _unit, 1] call autotest_fnc_checkEqual;

        // restore
        _unit removeItems _cig;
        _unit removeMagazines "cigs_morley_cigpack";
        removeHeadgear _unit;
        _saved params ["_headgear", "_goggles", "_hmd"];
        if (_headgear isNotEqualTo "") then { _unit addHeadgear _headgear };
        if (_goggles isNotEqualTo "") then { _unit addGoggles _goggles };
        if (_hmd isNotEqualTo "") then { _unit linkItem _hmd };
        if (_addedUniform) then { removeUniform _unit };
    }],

    ["Player: smoking stops when a covering helmet goes on", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };

        private _unit = player;
        private _saved = [headgear _unit, goggles _unit, hmd _unit];
        removeHeadgear _unit;
        removeGoggles _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        _unit setVariable ["cigs_isConsuming", false, true];

        _unit addGoggles "cigs_morley_cig0";
        [_unit] call cigs_core_fnc_smoking_start;
        private _started = [{ !isNil { player getVariable "cigs_loopData" } }, 10] call autotest_fnc_waitFor;
        ["smoking started", _started, true] call autotest_fnc_checkEqual;

        if (_started) then {
            uiSleep 3;
            private _t = diag_tickTime;
            _unit addHeadgear COVERED;
            // the loop's wait condition checks every frame (SlotItemChanged doesn't fire for addHeadgear), from the first
            // loop round on, 3.5 s after lighting up. First run: stopped about 3 s after the helmet went on.
            private _stopped = [{ isNil { player getVariable "cigs_loopData" } }, 10] call autotest_fnc_waitFor;
            ["stopped within 10 s", _stopped] call autotest_fnc_check;
            ["consuming flag cleared", _unit getVariable ["cigs_isConsuming", false], false] call autotest_fnc_checkEqual;
            [format ["took %1 s", (diag_tickTime - _t) toFixed 1], true] call autotest_fnc_check;
        };

        // restore
        _unit setVariable ["cigs_isConsuming", false, true];
        [{ isNil { player getVariable "cigs_loopData" } }, 40] call autotest_fnc_waitFor;
        removeGoggles _unit;
        removeHeadgear _unit;
        { deleteVehicle _x } forEach (_unit nearObjects ["WeaponHolder", 5]);
        _saved params ["_headgear", "_goggles", "_hmd"];
        if (_headgear isNotEqualTo "") then { _unit addHeadgear _headgear };
        if (_goggles isNotEqualTo "") then { _unit addGoggles _goggles };
        if (_hmd isNotEqualTo "") then { _unit linkItem _hmd };
    }, 90],

    ["AI: no dynamic smoking under a covering helmet", {
        private _group = createGroup [civilian, true];
        private _ai = _group createUnit ["C_man_1", getPosATL player vectorAdd [5, 5, 0], [], 0, "CAN_COLLIDE"];
        _ai setBehaviour "SAFE";
        removeHeadgear _ai;
        _ai addMagazine "cigs_morley_cigpack";

        ["free: can consume", [_ai, true] call cigs_ai_fnc_canConsume, true] call autotest_fnc_checkEqual;
        _ai addHeadgear COVERED;
        ["pilot helmet: can't consume", [_ai, true] call cigs_ai_fnc_canConsume, false] call autotest_fnc_checkEqual;

        deleteVehicle _ai;
    }]
]
