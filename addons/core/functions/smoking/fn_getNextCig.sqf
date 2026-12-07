#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Finds the next cigarette for chain lighting: a loose one in the inventory first (already out of its pack),
* otherwise a pack. It has to be smokable in the given slot (facewear or NVG version).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Slot the next one goes into - "GOGGLES" or "HMD" <STRING>
*
* Return Value:
* [] when there is none, otherwise <ARRAY>
* 0: Source - "ITEM" or "PACK" <STRING>
* 1: Inventory item or pack classname <STRING>
* 2: "ITEM": the classname for the slot - "PACK": "" (takeFromPack picks it) <STRING>
*
* Example:
* [player, "GOGGLES"] call cigs_core_fnc_getNextCig
*
* Public: No
*/

params ["_unit", "_slot"];

private _toGoggles = _slot isEqualTo "GOGGLES";
private _cfgSlot = ["CfgWeapons", "CfgGlasses"] select _toGoggles;
private _isSmokable = { getNumber (configFile >> _cfgSlot >> _this >> QPVAR(isSmokable)) == 1 };

// Loose ones in the inventory - converted to the slot's version: facewear "<class>", NVG "<class>_nv"
private _items = items _unit;
_items = _items arrayIntersect _items;

private _result = [];
{
    private _inSlot = switch (true) do {
        case (getNumber (configFile >> "CfgGlasses" >> _x >> QPVAR(isSmokable)) == 1): { [_x + "_nv", _x] select _toGoggles };
        case (getNumber (configFile >> "CfgWeapons" >> _x >> QPVAR(isSmokable)) == 1): { [_x, _x select [0, count _x - 3]] select _toGoggles };
        default { "" };
    };
    if (_inSlot isNotEqualTo "" && { _inSlot call _isSmokable }) exitWith { _result = ["ITEM", _x, _inSlot]; };
} forEach _items;

if (_result isNotEqualTo []) exitWith { _result };

// A pack of something smokable
private _itemProperty = [QPVAR(item_hmd), QPVAR(item_glasses)] select _toGoggles;
private _magazines = magazines _unit;
_magazines = _magazines arrayIntersect _magazines;

private _index = _magazines findIf {
    private _cfgPack = configFile >> "CfgMagazines" >> _x;
    getNumber (_cfgPack >> QPVAR(isPack)) == 1
    &&
    {
        private _item = [_cfgPack >> _itemProperty] call CBA_fnc_getCfgDataRandom;
        !isNil "_item" && { _item isEqualType "" } && { _item call _isSmokable }
    }
};

if (_index > -1) then { ["PACK", _magazines select _index, ""] } else { [] }
