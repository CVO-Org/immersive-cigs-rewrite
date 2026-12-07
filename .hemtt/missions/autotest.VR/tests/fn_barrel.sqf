/*
* Author: Zorn
* Lighting up at the hot barrel of your own weapon (#449, ACE Overheating).
* Sets ACE's barrel temperature on the player's rifle directly and checks the self-action's condition: below and above
* the threshold, setting at 0%, never fired, cooled down since the last shot. Then lights up for real and checks the
* rifle stays in hand. About 10 seconds.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["barrel"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Player: light up at a hot barrel", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        if (!isClass (configFile >> "CfgPatches" >> "ace_overheating")) exitWith { ["ACE Overheating not loaded"] call autotest_fnc_skip };
        if (!(missionNamespace getVariable ["ace_overheating_enabled", false])) exitWith { ["ACE Overheating disabled"] call autotest_fnc_skip };

        waitUntil { !isNull player && { time > 1 } };

        private _unit = player;
        private _weapon = "arifle_MX_F";
        private _tempVar = format ["ace_overheating_%1_temp", _weapon];
        private _timeVar = format ["ace_overheating_%1_time", _weapon];
        private _saved = [
            goggles _unit, hmd _unit, headgear _unit,
            missionNamespace getVariable ["cigs_core_set_light_from_barrel_threshold", 0.75],
            missionNamespace getVariable ["cigs_core_set_effect_combustion_chance", 0],
            primaryWeapon _unit
        ];

        // a plain mouth with a cigarette, the rifle in hand, nobody catches fire
        removeGoggles _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        removeHeadgear _unit;
        _unit setVariable ["cigs_isConsuming", false, true];
        _unit setVariable ["cigs_loopData", nil];
        _unit addGoggles "cigs_morley_cig0";
        if (primaryWeapon _unit isNotEqualTo "") then { _unit removeWeapon primaryWeapon _unit };
        _unit addWeapon _weapon;
        _unit selectWeapon _weapon;
        [{ currentWeapon _unit isEqualTo _weapon }, 5] call autotest_fnc_waitFor;
        ["rifle in hand", currentWeapon _unit, _weapon] call autotest_fnc_checkEqual;
        missionNamespace setVariable ["cigs_core_set_light_from_barrel_threshold", 0.75];
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", 0];

        private _setTemp = {
            params ["_temp", ["_age", 0]];
            _unit setVariable [_tempVar, _temp];
            _unit setVariable [_timeVar, CBA_missionTime - _age];
        };
        private _can = { [_unit] call cigs_core_fnc_canLightFromBarrel };

        // never fired
        _unit setVariable [_tempVar, nil];
        _unit setVariable [_timeVar, nil];
        ["never fired: heat 0", [_unit] call cigs_core_fnc_getBarrelHeat, 0] call autotest_fnc_checkEqual;
        ["never fired: no action", call _can, false] call autotest_fnc_checkEqual;

        // hot, just fired
        [900] call _setTemp;
        private _heat = [_unit] call cigs_core_fnc_getBarrelHeat;
        ["900 just now: heat about 0.9", _heat > 0.85 && { _heat <= 0.9 }, str _heat] call autotest_fnc_check;
        [900] call _setTemp;
        ["900 just now: action", call _can, true] call autotest_fnc_checkEqual;

        // warm, below the threshold
        [500] call _setTemp;
        ["500: no action", call _can, false] call autotest_fnc_checkEqual;

        // setting at 0% switches it off
        missionNamespace setVariable ["cigs_core_set_light_from_barrel_threshold", 0];
        [900] call _setTemp;
        ["setting 0%: no action", call _can, false] call autotest_fnc_checkEqual;
        missionNamespace setVariable ["cigs_core_set_light_from_barrel_threshold", 0.75];

        // hot once, but fired 10 minutes ago: ACE's cooling has to count
        [900, 600] call _setTemp;
        ["900 ten minutes ago: no action", call _can, false] call autotest_fnc_checkEqual;
        private _cooled = _unit getVariable [_tempVar, 0];
        ["900 ten minutes ago: stored value cooled", _cooled < 750, str _cooled] call autotest_fnc_check;

        // light up for real
        [900] call _setTemp;
        [_unit, _unit, true] call cigs_core_fnc_lightFromSource;   // what the ACE action calls
        private _lit = [{ _unit getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor;
        ["lit", _lit] call autotest_fnc_check;
        ["rifle still in hand", currentWeapon _unit, _weapon] call autotest_fnc_checkEqual;
        ["smoking: no action", call _can, false] call autotest_fnc_checkEqual;

        // restore - after the burn check lightFromSource scheduled (2-4 s), while the combustion chance is still 0:
        // with the chance restored it could set the player on fire during the next suite's cigarette
        uiSleep 5;
        [_unit] call cigs_core_fnc_stop_cig;
        [{ isNil { _unit getVariable "cigs_loopData" } }, 10] call autotest_fnc_waitFor;
        _unit setVariable ["cigs_isConsuming", false, true];
        _unit setVariable ["cigs_loopData", nil];
        _unit setVariable [_tempVar, nil];
        _unit setVariable [_timeVar, nil];
        missionNamespace setVariable ["cigs_core_set_light_from_barrel_threshold", _saved select 3];
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", _saved select 4];
        _unit removeWeapon _weapon;
        if ((_saved select 5) isNotEqualTo "") then { _unit addWeapon (_saved select 5) };
        removeGoggles _unit;
        if ((_saved select 0) isNotEqualTo "") then { _unit addGoggles (_saved select 0) };
        if ((_saved select 1) isNotEqualTo "") then { _unit linkItem (_saved select 1) };
        if ((_saved select 2) isNotEqualTo "") then { _unit addHeadgear (_saved select 2) };
    }, 60]
]
