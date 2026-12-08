#include "..\..\script_component.hpp"

/*
* Author: Zorn
* PostInit: adds "Field-strip" to the inventory context menu (CBA) of every butt that can be stripped (#456).
* Players only.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call cigs_litter_fnc_addFieldStripAction
*
* Public: No
*/

if (!hasInterface) exitWith {};

[
    "#All",
    "CONTAINER",
    [LLSTRING(fieldStrip), LLSTRING(fieldStrip_desc)],
    [],
    "",
    [
        { true },
        {
            params ["", "", "_item"];
            (_item call FUNC(getLeftover)) select 0
        }
    ],
    {
        params ["_unit", "", "_item"];
        [_unit, _item] call FUNC(fieldStrip);
    },
    false
] call CBA_fnc_addItemContextMenuOption;
