#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Field-strips one butt from the unit's inventory at once (#456): the butt goes, its leftover (a filter or a
* papirosa tube) goes into the inventory, or on the ground when there's no room. Raises the local event
* cigs_litter_fieldStripped [_unit, _butt, _leftover]. The action with its progress bar is cigs_litter_fnc_fieldStrip.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Butt class name <STRING>
*
* Return Value:
* Stripped <BOOL>
*
* Example:
* [player, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStripOne
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_item", "", [""]]];

(_item call FUNC(getLeftover)) params ["_canStrip", "_leftover"];
if (!_canStrip || { !(_item in items _unit) }) exitWith { false };

_unit removeItem _item;
if (_leftover != "") then {
    if (_unit canAdd _leftover) then {
        _unit addItem _leftover;
    } else {
        [_unit, _leftover] call FUNC(dropOnGround);
    };
};

[QGVAR(fieldStripped), [_unit, _item, _leftover]] call CBA_fnc_localEvent;
true
