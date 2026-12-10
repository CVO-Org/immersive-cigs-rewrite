/*
* Author: Zorn
* Coins on AI (#550): pack carriers get a few coins for the vending machines.
*
* 1. cigs_ai_fnc_getCoinItem: the vending CBA setting "Pay item" (default the coin), "" for a class that isn't loaded.
* 2. cigs_ai_fnc_addCoinsToUnit: probability 0 gives none, probability 1 gives 1 to max coins in the uniform,
*    an item (CfgWeapons) as pay item goes in as an item.
* 3. Live: NATO riflemen through the real chain (AI Cigs probability 100%, coin probability 100%): every one with packs
*    carries 1 to 3 coins; riflemen that came with a pack of their own get coins too.
* The settings are restored afterwards. About 20 seconds.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["coins"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define COIN "cigs_vending_coin"

[
    ["Coins on AI", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] && { !isNil "cigs_aiCigs_default" } };

        private _check = {
            params ["_name", "_ok", ["_detail", ""]];
            [_name, _ok, ["", _detail] select !_ok] call autotest_fnc_check;
        };
        private _coins = { { _x == COIN } count magazineCargo uniformContainer _this };

        // the settings this suite changes
        private _saved = ["cigs_vending_set_payItem", "cigs_ai_set_aiCigs_coinChance", "cigs_ai_set_aiCigs_coinMax", "cigs_ai_set_aiCigs_chance"] apply { [_x, missionNamespace getVariable _x] };

        // ---------------------------------------------------------------- 1. which coin
        ["CBA setting coin probability", missionNamespace getVariable ["cigs_ai_set_aiCigs_coinChance", "nil"], 0.25] call autotest_fnc_checkEqual;
        ["CBA setting max coins", missionNamespace getVariable ["cigs_ai_set_aiCigs_coinMax", "nil"], 3] call autotest_fnc_checkEqual;
        ["default coin: the pay item", [objNull] call cigs_ai_fnc_getCoinItem, COIN] call autotest_fnc_checkEqual;
        cigs_vending_set_payItem = "cigs_no_such_coin";
        ["a pay item that isn't loaded: none", [objNull] call cigs_ai_fnc_getCoinItem, ""] call autotest_fnc_checkEqual;
        cigs_vending_set_payItem = COIN;

        // ---------------------------------------------------------------- 2. addCoinsToUnit
        private _group = createGroup [west, true];
        private _unit = _group createUnit ["B_Soldier_F", [-3100, -3100, 0], [], 0, "CAN_COLLIDE"];
        _unit disableAI "ALL";
        _unit allowDamage false;
        sleep 1;
        { if (_x == COIN) then { _unit removeMagazine _x } } forEach magazines _unit;

        cigs_ai_set_aiCigs_coinChance = 0;
        ["probability 0: no coins", ([_unit] call cigs_ai_fnc_addCoinsToUnit) + (_unit call _coins), 0] call autotest_fnc_checkEqual;

        cigs_ai_set_aiCigs_coinChance = 1;
        cigs_ai_set_aiCigs_coinMax = 3;
        private _seen = [];
        for "_i" from 1 to 20 do {
            { if (_x == COIN) then { _unit removeMagazine _x } } forEach magazines _unit;
            private _added = [_unit] call cigs_ai_fnc_addCoinsToUnit;
            private _carried = _unit call _coins;
            [format ["round %1: 1 to 3 coins added (%2), all in the uniform (%3)", _i, _added, _carried], _added in [1, 2, 3] && { _carried == _added }] call _check;
            _seen pushBackUnique _added;
        };
        ["across 20 rounds more than one amount", count _seen > 1, str _seen] call _check;

        cigs_vending_set_payItem = "ItemWatch";
        private _watches = { _x == "ItemWatch" } count itemCargo uniformContainer _unit;
        private _added = [_unit] call cigs_ai_fnc_addCoinsToUnit;
        ["an item as pay item goes in as items", ({ _x == "ItemWatch" } count itemCargo uniformContainer _unit) - _watches, _added] call autotest_fnc_checkEqual;
        cigs_vending_set_payItem = COIN;
        deleteVehicle _unit;

        // ---------------------------------------------------------------- 3. live
        if ( missionNamespace getVariable ["cigs_ai_set_aiCigs_side_enabled_WEST", false] ) then {
            cigs_ai_set_aiCigs_chance = 1;
            private _module = missionNamespace getVariable "cigs_aiCigs_module";
            cigs_aiCigs_module = nil;

            private _units = [];
            private _own = [];
            for "_i" from 0 to 7 do {
                private _u = _group createUnit ["B_Soldier_F", [-3100 - 3 * _i, -3110, 0], [], 0, "CAN_COLLIDE"];
                _u disableAI "ALL";
                _u allowDamage false;
                // the last three came with a pack of their own (path 1 of processQueue)
                if ( _i > 4 ) then { ( uniformContainer _u ) addMagazineAmmoCargo ["cigs_morley_cigpack", 1, 12]; _own pushBack _u; } else { _units pushBack _u; };
            };

            private _start = time;
            sleep 6;
            waitUntil { sleep 1; isNil "cigs_ai_aiCigs_queue" || { time - _start > 120 } };
            sleep ((missionNamespace getVariable ["cigs_ai_set_aiCigs_delay", 5]) + 3);
            ["queue finished in time", isNil "cigs_ai_aiCigs_queue", format ["still busy after %1 s", round (time - _start)]] call _check;

            {
                private _packs = { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack") isEqualTo 1 } count magazineCargo uniformContainer _x;
                private _n = _x call _coins;
                [format ["rifleman %1: packs (%2) and 1 to 3 coins (%3)", _forEachIndex + 1, _packs, _n], _packs > 0 && { _n in [1, 2, 3] }] call _check;
            } forEach _units;
            {
                private _n = _x call _coins;
                [format ["rifleman %1 with his own pack: 1 to 3 coins (%2)", _forEachIndex + 1, _n], _n in [1, 2, 3]] call _check;
            } forEach _own;

            missionNamespace setVariable ["cigs_aiCigs_module", _module];
            { deleteVehicle _x } forEach (_units + _own);
        } else {
            ["live part skipped: AI Cigs off for WEST"] call autotest_fnc_log;
        };

        deleteGroup _group;
        { missionNamespace setVariable _x } forEach _saved;
    }, 180]
]
