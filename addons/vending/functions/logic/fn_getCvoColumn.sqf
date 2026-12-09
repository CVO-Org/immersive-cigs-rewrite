#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The tray spot the CVO raven's free pack drops into (#464, easter egg): the free spot next to the raven, i.e. the one
* whose memory point tray_<column> is nearest to tag_cvo (sideways), so the pack lands below where the player knocked.
* If that spot is taken, the next nearest free one.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* Column <NUMBER>, 0 = no free tray spot
*
* Example:
* cursorObject call cigs_vending_fnc_getCvoColumn
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (isNull _machine) exitWith { 0 };

private _tray = _machine getVariable [VAR_TRAY, []];
private _tagX = (_machine selectionPosition ["tag_cvo", "Memory"]) select 0;
private _best = 0;
private _bestDist = 1e10;
for "_i" from 1 to getNumber (configOf _machine >> QGVAR(columns)) do {
    if (isNull (_tray param [_i - 1, objNull])) then {
        private _dist = abs (((_machine selectionPosition [format ["tray_%1", _i], "Memory"]) select 0) - _tagX);
        if (_dist < _bestDist) then { _best = _i; _bestDist = _dist };
    };
};
_best
