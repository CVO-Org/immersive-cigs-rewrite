#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The part of cigs_api_fnc_makeUnitSmoke that runs where the unit is local, with everything resolved already.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Pack classname <STRING>
* 2: Lighter classname, "" for none <STRING>
* 3: Slot to clear when facewear and NVG are both taken - "GOGGLES" or "HMD" <STRING>
* 4: Add the unit to Dynamic AI Smoking afterwards, AI only <BOOL>
*
* Return Value:
* The unit is smoking or sucking now <BOOL>
*
* Example:
* [_unit, "cigs_morley_cigpack", "", "GOGGLES", false] call cigs_api_fnc_makeUnitSmoke_local
*
* Public: No
*/

params [ "_unit", "_pack", "_lighter", "_slot", "_addToDynamicSmoking" ];

if ( !local _unit || { !alive _unit } ) exitWith { false };
if ( _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false ) exitWith { false };
if ( [_unit] call EFUNC(core,isMouthCovered) ) exitWith { false };
if !( [_unit] call EFUNC(core,checkCompatibleSkeleton) ) exitWith { false };

private _isConsumable = { getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 } };

if ( _lighter isNotEqualTo "" ) then { [_unit, _lighter, true] call CBA_fnc_addItem; };     // the ground when there's no room

// Nothing to smoke in the slots yet: one from the pack
if !(
    (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable
    || { (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable }
) then {
    private _curGlasses = goggles _unit;
    private _curHMD = hmd _unit;

    private _targetSlot = switch (true) do {
        case (_curGlasses isEqualTo ""): { "GOGGLES" };
        case (_curHMD isEqualTo ""):     { "HMD" };
        default {
            // Both taken: the item in the given slot goes into the inventory, and back into the slot after smoking
            // (cigs_ai_fnc_returnItemToSlot, called by the loop's stop for every unit)
            private _stored = if (_slot isEqualTo "HMD") then { _unit unlinkItem _curHMD; _curHMD } else { removeGoggles _unit; _curGlasses };
            [_unit, _stored, true] call CBA_fnc_addItem;
            _unit setVariable [QEGVAR(ai,dynSmoke_storedItem), [_stored, _slot], true];
            _slot
        };
    };

    if ( _unit canAdd _pack ) then {
        _unit addMagazine _pack;
        [_unit, _pack, "", _targetSlot] call EFUNC(core,takeFromPack);
    } else {
        // No room for the pack: the cigarette goes straight into the slot
        if (_targetSlot isEqualTo "GOGGLES") then {
            _unit addGoggles ([configFile >> "CfgMagazines" >> _pack >> QPVAR(item_glasses)] call CBA_fnc_getCfgDataRandom);
        } else {
            _unit linkItem ([configFile >> "CfgMagazines" >> _pack >> QPVAR(item_hmd)] call CBA_fnc_getCfgDataRandom);
        };
    };
};

// Light it - no lighter needed (a lighter in the inventory is still used for the animation and sound)
switch (true) do {
    case (_unit call EFUNC(core,canStartSmoking)): { [_unit, true] call EFUNC(core,start_cig); };
    case (_unit call EFUNC(core,canStartSucking)): { [_unit] call EFUNC(core,start_suck); };
};

private _started = _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false;

if ( _started && { _addToDynamicSmoking } && { !(_unit call EFUNC(core,isPlayer)) } ) then {
    [QEGVAR(ai,EH_addUnitToFramework), _unit] call CBA_fnc_serverEvent;
};

_started
