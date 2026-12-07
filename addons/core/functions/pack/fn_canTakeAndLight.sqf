#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of "Light it up" under a pack: the cigarette taken from it lands in a free slot (see takeFromPack) and can
* be lit there right away, and there is something to light it with.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Pack class <STRING>
*
* Return Value:
* Can take and light <BOOL>
*
* Example:
* [player, "cigs_morley_cigpack"] call cigs_core_fnc_canTakeAndLight
*
* Public: No
*/

params ["_unit", "_pack"];

private _isConsumable = {
    getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 }
};

alive _unit
&&
{ _pack in magazines _unit }
&&
{ _unit getVariable [QPVAR(isConsuming), false] isEqualTo false }
&&
{ [_unit] call FUNC(checkCompatibleSkeleton) }
&&
{ !([_unit] call FUNC(isMouthCovered)) }
&&
{
    // Nothing consumable worn yet - else takeFromPack puts it into the inventory
    !( (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable )
    &&
    { !( (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable ) }
}
&&
{
    // The slot it lands in, facewear first - and what lands there is smokable (every option, for packs with a list)
    private _slot = switch (true) do {
        case (goggles _unit isEqualTo ""): { [QPVAR(item_glasses), "CfgGlasses"] };
        case (hmd _unit isEqualTo ""):     { [QPVAR(item_hmd), "CfgWeapons"] };
        default { [] };
    };
    _slot isNotEqualTo []
    &&
    {
        _slot params ["_property", "_cfgRoot"];
        private _entry = configFile >> "CfgMagazines" >> _pack >> _property;
        private _items = [[getText _entry], getArray _entry] select (isArray _entry);
        _items isNotEqualTo [""]
        &&
        { _items findIf { !(_x isEqualType "") || { getNumber (configFile >> _cfgRoot >> _x >> QPVAR(isSmokable)) != 1 } } == -1 }
    }
}
&&
{ [_unit] call FUNC(getLightSources) isNotEqualTo [] }
