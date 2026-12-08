#include "..\script_component.hpp"

/*
* Author: Zorn
* Init of a vending machine (init event handler in its config, on every machine, in 3DEN too): puts the default brand names
* (cigs_vending_names[]) on the tags and the sign text (cigs_vending_signText) on the sign.
* Done by script because the engine lowercases the hiddenSelectionsTextures[] of the config like file paths, which
* would turn "Marlboro" into "marlboro" in a procedural text texture.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* [cursorObject] call cigs_vending_fnc_initMachine
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (isNull _machine) exitWith {};

private _cfg = configOf _machine;
{
    [_machine, _forEachIndex + 1, _x] call FUNC(setPackName);
} forEach getArray (_cfg >> QGVAR(names));

private _sign = getArray (_cfg >> "hiddenSelections") find "sign";
if (_sign >= 0) then {
    _machine setObjectTexture [_sign, format [getText (_cfg >> QGVAR(signTexture)), getText (_cfg >> QGVAR(signText))]];
};
