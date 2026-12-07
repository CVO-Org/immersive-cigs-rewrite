/*
* Author: Zorn
* Chain lighting: the next cigarette comes from the inventory (a loose one first, otherwise a pack) and takes the place
* of the one being smoked, so the player never wears two at once while smoking. Also: taking from a pack while smoking
* goes into the inventory, and closing the inventory while smoking moves a second cigarette out of the other slot.
* About 30 seconds; the player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["chainLight"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Chain lighting: one cigarette at a time", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };
        uiSleep 2;

        private _unit = player;
        private _pack  = "cigs_morley_cigpack";
        private _cig   = "cigs_morley_cig0";
        private _cigNv = "cigs_morley_cig0_nv";
        private _isMorley = { _this find "cigs_morley_cig" == 0 };

        private _isPack = { getNumber (configFile >> "CfgMagazines" >> _this >> "cigs_isPack") == 1 };
        private _isLooseCig = {
            getNumber (configFile >> "CfgGlasses" >> _this >> "cigs_isSmokable") == 1
            || { getNumber (configFile >> "CfgWeapons" >> _this >> "cigs_isSmokable") == 1 }
        };

        // ---------------------------------------------------------------- setup: nothing smokable on the player
        private _savedGoggles = goggles _unit;
        private _savedHmd = hmd _unit;
        private _savedHeadgear = headgear _unit;
        private _savedPacks = magazinesAmmoFull _unit select { (_x select 0) call _isPack } apply { [_x select 0, _x select 1] };
        private _savedItems = items _unit select { _x call _isLooseCig };
        private _addedUniform = false;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam"; _addedUniform = true };
        removeHeadgear _unit;  // a helmet that covers the mouth would block lighting up
        { _unit removeMagazines (_x select 0) } forEach _savedPacks;
        { _unit removeItem _x } forEach _savedItems;

        private _packAmmo = {
            private _n = 0;
            { if ((_x select 0) isEqualTo _pack) then { _n = _n + (_x select 1) } } forEach magazinesAmmoFull _unit;
            _n
        };
        private _looseMorley = { { _x call _isMorley } count items _unit };

        private _reset = {
            private _data = _unit getVariable "cigs_loopData";
            if (!isNil "_data") then { [_unit, _data, true, true] call cigs_core_fnc_loopStop };
            _unit setVariable ["cigs_isConsuming", false, true];
            _unit setVariable ["cigs_loopData", nil];
            removeGoggles _unit;
            if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
            _unit removeMagazines _pack;
            { if (_x call _isMorley) then { _unit removeItem _x } } forEach items _unit;
            { deleteVehicle _x } forEach (_unit nearObjects ["WeaponHolder", 5]);
        };

        // Equips the cigarette and lights it. Returns its loopData, nil when it didn't start.
        private _smoke = {
            params ["_slot"];
            if (_slot isEqualTo "GOGGLES") then { _unit addGoggles _cig } else { _unit linkItem _cigNv };
            [_unit] call cigs_core_fnc_smoking_start;
            [{ !isNil { _unit getVariable "cigs_loopData" } }, 5] call autotest_fnc_waitFor;
            _unit getVariable "cigs_loopData"
        };

        // Chain lights and checks the new cigarette burns in the same slot, the other one empty
        private _chain = {
            params ["_name", "_slot", "_oldData"];
            [_unit] call cigs_core_fnc_chainLight;
            private _new = [{
                private _data = _unit getVariable "cigs_loopData";
                !isNil "_data" && { !(_data isEqualRef _oldData) }
            }, 5] call autotest_fnc_waitFor;
            [_name + ": a new one burns", _new] call autotest_fnc_check;
            private _data = _unit getVariable ["cigs_loopData", createHashMap];
            [_name + ": smoking, same slot", [_unit getVariable ["cigs_isConsuming", false], _data get "itemType"], ["SMOKE", _slot]] call autotest_fnc_checkEqual;
            private _inSlot = [hmd _unit, goggles _unit] select (_slot isEqualTo "GOGGLES");
            private _other  = [goggles _unit, hmd _unit] select (_slot isEqualTo "GOGGLES");
            [_name + ": a cigarette in the slot, the other slot empty", [_inSlot call _isMorley, _other], [true, ""]] call autotest_fnc_checkEqual;
        };


        // ---------------------------------------------------------------- nothing to light: no action
        call _reset;
        private _data = ["GOGGLES"] call _smoke;
        ["no pack, no loose one: smoking", !isNil "_data"] call autotest_fnc_check;
        ["no pack, no loose one: no chain lighting", [_unit] call cigs_core_fnc_canChainLight, false] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- from a pack, facewear
        call _reset;
        _unit addMagazine _pack;
        _data = ["GOGGLES"] call _smoke;
        ["pack: can chain light", [_unit] call cigs_core_fnc_canChainLight, true] call autotest_fnc_checkEqual;
        private _before = call _packAmmo;
        ["pack (facewear)", "GOGGLES", _data] call _chain;
        ["pack: one cigarette less in the pack", call _packAmmo, _before - 1] call autotest_fnc_checkEqual;
        ["pack: no loose cigarette left over", call _looseMorley, 0] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- a loose one first, NVG slot (converted to the _nv version)
        call _reset;
        _unit addMagazine _pack;
        _unit addItem _cig;
        _data = ["HMD"] call _smoke;
        _before = call _packAmmo;
        ["loose (NVG)", "HMD", _data] call _chain;
        ["loose: the loose one was used", call _looseMorley, 0] call autotest_fnc_checkEqual;
        ["loose: the pack is untouched", call _packAmmo, _before] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- taking from a pack while smoking: into the inventory
        call _reset;
        _unit addMagazine _pack;
        _data = ["GOGGLES"] call _smoke;
        [_unit, _pack] call cigs_core_fnc_takeFromPack;
        ["take while smoking: NVG slot stays empty", hmd _unit, ""] call autotest_fnc_checkEqual;
        ["take while smoking: the new one is in the inventory", call _looseMorley, 1] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- closing the inventory while smoking in the NVG slot
        call _reset;
        _data = ["HMD"] call _smoke;
        _unit addGoggles _cig;
        _unit action ["Gear", objNull];
        private _opened = [{ !isNull findDisplay 602 }, 5] call autotest_fnc_waitFor;
        ["inventory opened", _opened] call autotest_fnc_check;
        if (_opened) then {
            (findDisplay 602) closeDisplay 2;
            [{ isNull findDisplay 602 }, 5] call autotest_fnc_waitFor;
            uiSleep 0.5;
            ["inventory closed: still smoking in the NVG slot", [_unit getVariable ["cigs_isConsuming", false], hmd _unit call _isMorley], ["SMOKE", true]] call autotest_fnc_checkEqual;
            ["inventory closed: the second one moved to the inventory", [goggles _unit, call _looseMorley], ["", 1]] call autotest_fnc_checkEqual;
        };


        // ---------------------------------------------------------------- restore
        call _reset;
        { _unit addMagazine _x } forEach _savedPacks;
        { _unit addItem _x } forEach _savedItems;
        if (_savedGoggles isNotEqualTo "") then { _unit addGoggles _savedGoggles };
        if (_savedHmd isNotEqualTo "") then { _unit linkItem _savedHmd };
        if (_savedHeadgear isNotEqualTo "") then { _unit addHeadgear _savedHeadgear };
        if (_addedUniform) then { removeUniform _unit };
    }, 90]
]
