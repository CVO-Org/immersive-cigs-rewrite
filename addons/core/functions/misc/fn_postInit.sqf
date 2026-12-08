#include "..\..\script_component.hpp"

/*
* Author: Zorn
* post Init Function
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fnc_functionname
*
* Public: No
*/


// Common
[ QGVAR(EH_notify), CBA_fnc_notify ] call CBA_fnc_addEventHandler;

// Loop, locality change
[
    QGVAR(EH_loop),
    {
        params ["_unit","_loopData"];
        _unit call FUNC(add_slotItemChanged_EH);
        _unit setVariable [QPVAR(loopData), _loopData];
        _this call FUNC(loop);
    }
] call CBA_fnc_addEventHandler;

// [ QGVAR(EH_smoking), FUNC(smoking) ] call CBA_fnc_addEventHandler; // ToDo
// [ QGVAR(EH_sucking), FUNC(sucking) ] call CBA_fnc_addEventHandler; // ToDo

// Light others cigs
[ QGVAR(EH_smoking_start), FUNC(start_cig) ] call CBA_fnc_addEventHandler;

// Light a cigarette from another burning cigarette - where the lighting unit is local
[ QGVAR(EH_lightFromSource), FUNC(lightFromSource) ] call CBA_fnc_addEventHandler;

// Pay respect - place the cigarette where the target is local
[ QGVAR(EH_payRespect_target), FUNC(payRespect_target) ] call CBA_fnc_addEventHandler;

// Effects
[ QGVAR(EH_smoke_effect),   FUNC(smoke_effect)   ] call CBA_fnc_addEventHandler;
[ QGVAR(EH_light_lighter),  FUNC(light_lighter)  ] call CBA_fnc_addEventHandler;
[ QGVAR(EH_light_cig_glow), FUNC(light_cig_glow) ] call CBA_fnc_addEventHandler;

// Advanced Fatigue
[QGVAR(EH_cough), FUNC(cough_server)] call CBA_fnc_addEventHandler;
[QGVAR(EH_aleart), FUNC(cough_aleart)] call CBA_fnc_addEventHandler;



// Pickup objects (#458): the server hands the item over, the unit's machine adds it (inventory, or the ground when it's full)
[ QGVAR(EH_pickup_take), FUNC(pickup_take_server) ] call CBA_fnc_addEventHandler;
[ QGVAR(EH_pickup_give), {
    params ["_unit", "_item"];
    [_unit, _item, true] call CBA_fnc_addItem;
} ] call CBA_fnc_addEventHandler;


// Stops unit smoking when unconscious
if ( isServer && { isClass (configFile >> "CfgPatches" >> "ace_medical") } ) then {
    ["ace_unconscious", {
        params ["_unit", "_isUncon"];
        if ( _isUncon && { _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false } ) then {
            _unit setVariable [QPVAR(isConsuming), false, true];
        };
    }] call CBA_fnc_addEventHandler;
};

if !(hasInterface) exitWith {};

// ACE action to light a cigarette at fire sources (campfires, burning units, ...)
[] call FUNC(addFireActions);

// "Take" on pickup objects: ACE interaction, or a scroll-wheel action without ACE
[] call FUNC(pickup_addActions);

// I dont remember why this waits for cba settings :harold:
private _code = {
    // reset isSmoking/isSucking variable on respawn
    player addEventHandler ["Respawn", {
        player setVariable [QPVAR(isConsuming), false];
    }];

    // One at a time: if 2 suckable/smokable items are equipped, the one not being consumed goes back into the inventory
    // (the NVG one when neither is). Chain lighting takes the next cigarette from the inventory.
    player addEventHandler ["InventoryClosed", {
        params ["_unit", "_container"];

        private _isConsumable = {
            getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 }
        };
        if !(
            (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable
            && { (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable }
        ) exitWith {};

        private _loopData = _unit getVariable QPVAR(loopData);
        private _consumedInHMD = _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false
            && { !isNil "_loopData" }
            && { _loopData get "itemType" isEqualTo "HMD" };

        private _item = "";
        if (_consumedInHMD) then {
            _item = goggles _unit;
            removeGoggles _unit;
        } else {
            _item = hmd _unit;
            _unit unlinkItem _item;
        };
        [_unit, _item, true] call CBA_fnc_addItem;  // Inventory, or the ground when it's full
    }];
};

if (missionNamespace getVariable ["cba_settings_ready",false]) then _code else { ["CBA_settingsInitialized",_code,[]] call CBA_fnc_addEventHandler; };

// IS LOADED
PVAR(isLoaded_SOG) = isClass (configFile >> "CfgPatches" >> "weapons_f_vietnam_c");
