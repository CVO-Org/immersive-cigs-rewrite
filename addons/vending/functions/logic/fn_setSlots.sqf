#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets what a vending machine sells: one pack class per column, from the viewer's left. Updates the slot contents
* (cigs_vending_slots, public), the packs behind the windows (setObjectTextureGlobal, JIP included) and the names on
* the tags (on every client). Entries that are "" or can't be sold (cigs_vending_fnc_getPackInfo) leave the column
* empty; missing entries too, extra entries are left out. Stock and credit stay; a machine without them yet gets its
* starting stock (3DEN "Stock per column") and no credit. Packs already lying in the tray stay there.
* Used by the machine's setup at mission start; missions and Zeus tools can call it any time.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Pack magazine classes, one per column <ARRAY of STRINGs>
*
* Return Value:
* The slots set <ARRAY of STRINGs>, [] when not called on the server
*
* Example:
* [cursorObject, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_nil_cigpack"]] call cigs_vending_fnc_setSlots
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_packs", [], [[]]]];

if (!isServer || { isNull _machine }) exitWith { [] };

private _columns = getNumber (configOf _machine >> QGVAR(columns));
private _slots = [];
for "_i" from 0 to _columns - 1 do {
    private _pack = _packs param [_i, ""];
    if !(_pack isEqualType "") then { _pack = "" };
    _pack = toLower _pack;
    if ((_pack call FUNC(getPackInfo)) isEqualTo []) then { _pack = "" };
    _slots pushBack _pack;
};
_machine setVariable [VAR_SLOTS, _slots, true];

// state the machine needs, the first time
private _stock = _machine getVariable [VAR_STOCK, []];
if (count _stock != _columns) then {
    private _start = floor (_machine getVariable [QGVAR(stockStart), -1]) max -1;
    _stock = [];
    for "_i" from 1 to _columns do { _stock pushBack _start };
    _machine setVariable [VAR_STOCK, _stock, true];
};
private _tray = _machine getVariable [VAR_TRAY, []];
if (count _tray != _columns) then {
    _tray = [];
    for "_i" from 1 to _columns do { _tray pushBack objNull };
    _machine setVariable [VAR_TRAY, _tray, true];
};
if (isNil { _machine getVariable VAR_CREDIT }) then { _machine setVariable [VAR_CREDIT, 0, true] };

_machine call FUNC(updateWindows);
[QGVAR(EH_refresh), [_machine]] call CBA_fnc_globalEvent;

_slots
