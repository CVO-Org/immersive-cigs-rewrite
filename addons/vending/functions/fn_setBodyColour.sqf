#include "..\script_component.hpp"

/*
* Author: Zorn
* Paints a vending machine's body in one of the colours of its config (cigs_vending_bodyColours[]: [name, texture]).
* Local effect: the 3DEN attribute "Colour" runs it on every machine. An unknown name keeps the config's texture.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Colour <STRING> (default: "red"), one of the names in cigs_vending_bodyColours[]
*
* Return Value:
* The texture set <STRING>, "" if none
*
* Example:
* [cursorObject, "green"] call cigs_vending_fnc_setBodyColour
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_colour", "red", [""]]];

if (isNull _machine) exitWith { "" };

private _cfg = configOf _machine;
private _index = getArray (_cfg >> "hiddenSelections") findIf { _x == "body" };
if (_index < 0) exitWith { "" };

private _entry = getArray (_cfg >> QGVAR(bodyColours)) select { (_x select 0) == toLower _colour };
private _texture = if (_entry isEqualTo []) then {
    getArray (_cfg >> "hiddenSelectionsTextures") param [_index, ""]
} else {
    _entry select 0 select 1
};

_machine setObjectTexture [_index, _texture];
_machine setVariable [QGVAR(bodyColour), toLower _colour];
_texture
