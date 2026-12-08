#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Lights the next cigarette from the one the unit is smoking. The current one is put out and the next one - a loose
* one from the inventory, otherwise one from a pack - goes into the same slot.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call cigs_core_fnc_chainLight
*
* Public: No
*/

params ["_unit"];

if !([_unit] call FUNC(canChainLight)) exitWith {};

private _loopData = _unit getVariable QPVAR(loopData);
private _slot = _loopData get "itemType";
([_unit, _slot] call FUNC(getNextCig)) params ["_source", "_class", "_inSlot"];

// Put out the current cigarette - without animation, lighting the new one plays its own. Frees the slot.
[_unit, _loopData, true] call FUNC(loopStop);

// The next one into the same slot
switch (_source) do {
    case "ITEM": {
        _unit removeItem _class;
        if (_slot isEqualTo "GOGGLES") then { _unit addGoggles _inSlot } else { _unit linkItem _inSlot };
    };
    case "PACK": { [_unit, _class, "", _slot] call FUNC(takeFromPack); };
};

// Light it from the stub
[_unit, _unit, false, "CHAIN"] call FUNC(lightFromSource);
