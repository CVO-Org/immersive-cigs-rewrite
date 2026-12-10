#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets the global default from a script or the Zeus module Global Defaults: entry N is what column N sells on every
* machine on Global Default, the top level of the chain (cigs_vending_fnc_getDefaultSlots). Entries take the values of
* cigs_vending_fnc_setSlots: "#regional", "#international", "#random", "" (empty) or a pack class, or "#builtin" (the
* built-in default, whatever the levels below say). "#default" (or nil, or a missing entry) leaves the column to the 3DEN
* module, the CBA settings and the built-in default. [] clears it.
* Overwrite (the Zeus module): every column is set, "#default" and missing ones to "#builtin", so the levels below no
* longer count.
* Stores cigs_vending_defaultSlots (public) and rolls every machine on Global Default again, the next frame.
* Runs on the server: called elsewhere, it sends itself there.
*
* Arguments:
* 0: One entry per column <ARRAY of STRINGs>
* 1: Overwrite <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [["cigs_matelot_cigpack", "#regional", "", "#default", "#random"]] call cigs_vending_fnc_setDefaultSlots
* [[]] call cigs_vending_fnc_setDefaultSlots
* [["cigs_matelot_cigpack"], true] call cigs_vending_fnc_setDefaultSlots
*
* Public: Yes
*/

params [["_slots", [], [[]]], ["_overwrite", false, [false]]];

if (!isServer) exitWith { [QGVAR(EH_defaults), [_slots, _overwrite]] call CBA_fnc_serverEvent };

// nil and anything that isn't a string: left to the next level
_slots = _slots apply { if (isNil "_x" || { !(_x isEqualType "") }) then { "#default" } else { toLower _x } };
if (_overwrite) then {
    _slots resize (count _slots max ([] call FUNC(getMaxColumns)));
    _slots = _slots apply { if (isNil "_x" || { _x isEqualTo "#default" }) then { "#builtin" } else { _x } };
};
// trailing "#default" entries say nothing
while { _slots isNotEqualTo [] && { (_slots select -1) == "#default" } } do { _slots deleteAt (count _slots - 1) };

missionNamespace setVariable [QGVAR(defaultSlots), _slots, true];
[] call FUNC(rerollDefaults);
