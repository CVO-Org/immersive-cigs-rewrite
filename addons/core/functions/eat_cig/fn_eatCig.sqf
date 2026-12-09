#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The unit eats the cigarette/lollipop in one of its slots: sound, a burn (ACE Medical) when it's the burning one, and
* the smoking/sucking stops at once when it's the one being consumed. Raises cigs_api_eatCig.
* Used by the inventory context menu (which removes the item itself) and cigs_api_fnc_eatCig.
* Executed where the unit is local.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Item classname <STRING>
* 2: Slot - "GOGGLES" or "HMD" <STRING>
* 3: Remove the item from the slot <BOOL> (default: true)
*
* Return Value:
* None
*
* Example:
* [player, goggles player, "GOGGLES"] call cigs_core_fnc_eatCig
*
* Public: No
*/

params ["_unit", "_item", "_slot", ["_removeItem", true, [true]]];

// Play Sound
private _sound = selectRandom [QPVAR(eat_bread_1), QPVAR(eat_bread_2), QPVAR(eat_bread_3), QPVAR(eat_bread_4), QPVAR(eat_bread_5)];
[_unit, _sound, nil, true, true, true] call CBA_fnc_globalSay3D;

private _loopData = _unit getVariable [QPVAR(loopData), createHashMap];
private _isCurrent = _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false
    && { _item isEqualTo (_loopData getOrDefault ["itemClass", ""]) }
    && { _slot isEqualTo (_loopData getOrDefault ["itemType", ""]) };

// Add Damage when eating the burning cigarette - not a second, unlit one - ACE Medical only
if (
    _isCurrent
    && { _unit getVariable [QPVAR(isConsuming), false] isEqualTo "SMOKE" }
    && { isClass (configFile >> "CfgPatches" >> "ace_medical") }
) then {
    [_unit, 0.5 + random 0.5, "head", "burn", _unit] call ace_medical_fnc_addDamageToUnit;
};

if (_removeItem) then {
    switch (_slot) do {
        case "GOGGLES": { if (goggles _unit isEqualTo _item) then { removeGoggles _unit }; };
        case "HMD":     { if (hmd _unit isEqualTo _item) then { _unit unlinkItem _item }; };
    };
};

// Eaten: nothing is left - stop now instead of at the loop's next check, without animation
if (_isCurrent) then { [_unit, _loopData, true, true] call FUNC(loopStop); };

// API
[QEGVAR(api,eatCig),  [_unit, _item, _slot]] call CBA_fnc_localEvent;
