#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The field-strip action (#456): strips one butt from the inventory behind a progress bar, then the next one, until
* no butt that can be stripped is left or the player stops (ESC, or the butt is gone). Cigar butts are skipped.
* Called from the inventory context menu of a butt (cigs_litter_fnc_addFieldStripAction).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Butt class name <STRING>
*
* Return Value:
* None
*
* Example:
* [player, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStrip
*
* Public: No
*/

#define STRIP_TIME 2.5

params [["_unit", objNull, [objNull]], ["_item", "", [""]]];

if (!((_item call FUNC(getLeftover)) select 0) || { !(_item in items _unit) }) exitWith {};

[
    format [LLSTRING(fieldStrip_progress), getText (configFile >> "CfgWeapons" >> _item >> "displayName")],
    STRIP_TIME,
    {
        (_this select 0) params ["_unit", "_item"];
        alive _unit && { _item in items _unit }
    },
    {
        (_this select 0) params ["_unit", "_item"];
        if !([_unit, _item] call FUNC(fieldStripOne)) exitWith {};
        // the next one: this butt again, else any other that can be stripped
        private _next = items _unit select { (_x call FUNC(getLeftover)) select 0 };
        if (_next isEqualTo []) exitWith {};
        _next = [_next select 0, _item] select (_item in _next);
        // a new progress bar only after this one has closed
        [FUNC(fieldStrip), [_unit, _next]] call CBA_fnc_execNextFrame;
    },
    {},
    [_unit, _item]
] call CBA_fnc_progressBar;
