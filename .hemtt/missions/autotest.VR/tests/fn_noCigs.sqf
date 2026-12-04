/*
* Author: Zorn
* Non-smokers (#409): unit classes with cigs_noCigs = 1 (snipers, divers). One unit of every spawnable class goes through
* the real chain with the mission's module cleared: getCigItems gives nothing, and the unit carries no pack and no lighter.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["noCigs"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Non-smokers: cigs_noCigs", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] && { !isNil "cigs_aiCigs_default" } };

        private _check = {
            params ["_name", "_ok", ["_detail", ""]];
            [_name, _ok, ["", _detail] select !_ok] call autotest_fnc_check;
        };
        private _isItem = { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack") isEqualTo 1 || { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isLighter") isEqualTo 1 } };

        private _classes = ( "getNumber (_x >> 'cigs_noCigs') isEqualTo 1 && { getNumber (_x >> 'scope') isEqualTo 2 }" configClasses (configFile >> "CfgVehicles") ) apply { configName _x };
        // 3CB ships some classes (the Weferlingen sniper and spotter) with an unexpanded macro string in
        // UK3CB_loadout_magazines[], which errors in 3CB's own loadout script on spawn: config checks only for those.
        private _broken = _classes select { getArray (configFile >> "CfgVehicles" >> _x >> "UK3CB_loadout_magazines") findIf { _x isEqualType "" } > -1 };
        {
            [format ["%1 is a non-smoker (config only: 3CB loadout bug)", _x], getNumber (configFile >> "CfgVehicles" >> _x >> "cigs_noCigs") isEqualTo 1] call _check;
        } forEach _broken;
        _classes = _classes - _broken;
        [format ["%1 spawnable non-smoker classes (%2 left out for the 3CB loadout bug)", count _classes, count _broken]] call autotest_fnc_log;
        ["there are non-smoker classes", _classes isNotEqualTo []] call _check;

        private _module = missionNamespace getVariable "cigs_aiCigs_module";
        cigs_aiCigs_module = nil;

        private _groups = createHashMap;
        private _units = [];
        {
            private _side = [east, west, independent, civilian] select ( getNumber (configFile >> "CfgVehicles" >> _x >> "side") min 3 );
            private _group = _groups getOrDefault [str _side, grpNull];
            if ( isNull _group ) then { _group = createGroup [_side, true]; _groups set [str _side, _group]; };
            private _unit = _group createUnit [_x, [-4000 - 3 * (_forEachIndex mod 40), -4000 - 3 * floor (_forEachIndex / 40), 0], [], 0, "CAN_COLLIDE"];
            _unit disableAI "ALL";
            _unit allowDamage false;
            _units pushBack _unit;
        } forEach _classes;

        private _start = time;
        sleep 6;
        waitUntil { sleep 1; isNil "cigs_ai_aiCigs_queue" || { time - _start > 240 } };
        sleep ((missionNamespace getVariable ["cigs_ai_set_aiCigs_delay", 5]) + 3);

        {
            private _class = typeOf _x;
            [format ["%1 getCigItems is empty", _class], ([_x] call cigs_ai_fnc_getCigItems) isEqualTo [], str ([_x] call cigs_ai_fnc_getCigItems)] call _check;
            private _carried = ( magazineCargo uniformContainer _x ) select _isItem;
            [format ["%1 carries no pack and no lighter", _class], _carried isEqualTo [], str _carried] call _check;
        } forEach _units;

        missionNamespace setVariable ["cigs_aiCigs_module", _module];
        { deleteVehicle _x } forEach _units;
        { deleteGroup _x } forEach values _groups;
    }, 360]
]
