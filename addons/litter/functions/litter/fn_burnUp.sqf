#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Replaces the smokable in the unit's slot with a burned-up one (#456), when the unit catches fire while smoking
* (ACE Fire, e.g. spontaneous combustion). It is charred, can't be smoked, and stays until it is taken off:
* cigs_litter_burnedCig / cigs_litter_burnedCigar in the facewear slot, the same with _nv in the NVG slot.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Loop data <HASHMAP>
*
* Return Value:
* The burned-up class name <STRING>
*
* Example:
* [player, _loopData] call cigs_litter_fnc_burnUp
*
* Public: No
*/

params ["_unit", "_loopData"];

private _itemClass = _loopData get "itemClass";
private _itemType = _loopData get "itemType";

private _butt = [_itemClass] call FUNC(getButt);
private _isCigar = getText (configFile >> "CfgWeapons" >> _butt >> QPVAR(type)) isEqualTo "cigar"
    || { "cigar" in toLowerANSI _itemClass };

private _burned = [QGVAR(burnedCig), QGVAR(burnedCigar)] select _isCigar;
if (_itemType isEqualTo "HMD") then { _burned = _burned + "_nv" };

// out of the slot, then the burned-up one in its place
[_unit, _loopData, true] call EFUNC(core,drop_cig);
if (_itemType isEqualTo "HMD") then { _unit linkItem _burned } else { _unit addGoggles _burned };

_burned
