#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts the packs behind a vending machine's windows (hiddenSelections pack_<column>) for everyone: the column's pack
* while it has stock, nothing (an empty window) when the column is empty or sold out. Server only; only the windows
* that change are sent.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* cursorObject call cigs_vending_fnc_updateWindows
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (!isServer || { isNull _machine }) exitWith {};

private _selections = getArray (configOf _machine >> "hiddenSelections");
private _slots = _machine getVariable [VAR_SLOTS, []];
private _stock = _machine getVariable [VAR_STOCK, []];
private _shown = _machine getVariable [QGVAR(windows), []];

{
    private _index = _selections find format ["pack_%1", _forEachIndex + 1];
    if (_index < 0) then { continue };
    private _texture = "";
    if (_x isNotEqualTo "" && { (_stock param [_forEachIndex, -1]) != 0 }) then {
        _texture = (_x call FUNC(getPackInfo)) param [1, ""];
    };
    if ((_shown param [_forEachIndex, -1]) isNotEqualTo _texture) then {
        _machine setObjectTextureGlobal [_index, _texture];
        _shown set [_forEachIndex, _texture];
    };
} forEach _slots;

_machine setVariable [QGVAR(windows), _shown];
