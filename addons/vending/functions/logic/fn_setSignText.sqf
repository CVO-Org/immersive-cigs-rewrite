#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets the text on a vending machine's sign, for everyone. Empty text = the word for cigarettes in each player's own
* language (stringtable), set by each client itself. Double quotes are taken out, they would end the texture string.
* The 3DEN attribute "Sign text" calls it: in 3DEN on the machine itself, in a mission on the server.
* JIP players get it through the machine's init (cigs_vending_fnc_initMachine).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Text <STRING> (default: "")
*
* Return Value:
* None
*
* Example:
* [cursorObject, "TABAK"] call cigs_vending_fnc_setSignText
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_text", "", [""]]];

if (isNull _machine) exitWith {};

_text = (_text splitString """") joinString "";
_machine setVariable [QGVAR(signText), _text, true];

if (is3DEN) then {
    _machine call FUNC(refresh);
} else {
    [QGVAR(EH_refresh), [_machine]] call CBA_fnc_globalEvent;
};
