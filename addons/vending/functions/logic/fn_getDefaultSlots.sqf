#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The global default: what column N sells on every machine on Global Default ("#default" in cigs_vending_fnc_setSlots).
* Column numbers are global, column N is the same on every machine. Per column the first of these that sets it wins:
* 1. cigs_vending_defaultSlots: a script or the Zeus module Global Defaults (cigs_vending_fnc_setDefaultSlots)
* 2. the 3DEN module Global Defaults (cigs_vending_moduleSlots)
* 3. the CBA settings "Global default: column N" (cigs_vending_set_defaultColumn_N), per mission or server
* 4. built-in: "#default", which setSlots fills from the terrain's packs and the global list (cigs_vending_fnc_getPackPool)
* A level sets a column with "#regional", "#international", "#random", "" (empty) or a pack that can be sold
* (cigs_vending_fnc_getPackInfo), or "#builtin" (the built-in default, the levels below don't count). "#default", a
* missing entry or a pack that isn't loaded leaves it to the next level.
*
* Arguments:
* 0: Columns <NUMBER> (default: as many as the machine with the most columns has, cigs_vending_fnc_getMaxColumns)
*
* Return Value:
* One entry per column, lower case <ARRAY of STRINGs>: what the first level that sets the column says, "#default" for
* the built-in default
*
* Example:
* [8] call cigs_vending_fnc_getDefaultSlots
*
* Public: Yes
*/

params [["_columns", -1, [0]]];
if (_columns < 0) then { _columns = [] call FUNC(getMaxColumns) };

private _api = missionNamespace getVariable [QGVAR(defaultSlots), []];
if !(_api isEqualType []) then { _api = [] };
private _module = missionNamespace getVariable [QGVAR(moduleSlots), []];
if !(_module isEqualType []) then { _module = [] };

private _keywords = ["#regional", "#international", "#random", "", "#builtin"];
private _slots = [];
for "_i" from 0 to _columns - 1 do {
    private _cba = missionNamespace getVariable [format ["%1_%2", QSET(defaultColumn), _i + 1], "#default"];
    private _value = "#default";
    {
        if !(_x isEqualType "") then { continue };
        private _entry = toLower _x;
        if (_entry in _keywords || { (_entry call FUNC(getPackInfo)) isNotEqualTo [] }) exitWith { _value = _entry };
    } forEach [_api param [_i, "#default"], _module param [_i, "#default"], _cba];
    _slots pushBack ([_value, "#default"] select (_value == "#builtin"));
};
_slots
