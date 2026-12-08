#include "..\script_component.hpp"

/*
* Author: Zorn
* Paints a vending machine's body: one of the colours (cigs_vending_bodyColours[]) at one of the weathering levels
* (cigs_vending_bodyWeatherings[]) of its config. Sets the body's texture and material; a new machine also loses the
* grime over the sign and the plate and most of the stickers (cigs_vending_hiddenWhenNew[]).
* Local effect: the 3DEN attributes "Colour" and "Weathering" run it on every machine. Each argument left "" keeps
* the machine's current value; an unknown name falls back to the config's default (cigs_vending_bodyDefault[]).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Colour <STRING> (default: ""), one of the names in cigs_vending_bodyColours[], e.g. "red", "cream"
* 2: Weathering <STRING> (default: ""), one of cigs_vending_bodyWeatherings[]: "new", "light", "weathered"
*
* Return Value:
* [colour, weathering] set <ARRAY>, [] if the machine has no body
*
* Example:
* [cursorObject, "green"] call cigs_vending_fnc_setBody
* [cursorObject, "", "new"] call cigs_vending_fnc_setBody
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_colour", "", [""]], ["_weathering", "", [""]]];

if (isNull _machine) exitWith { [] };

private _cfg = configOf _machine;
private _selections = getArray (_cfg >> "hiddenSelections");
private _index = _selections find "body";
if (_index < 0) exitWith { [] };

getArray (_cfg >> QGVAR(bodyDefault)) params [["_defColour", "red"], ["_defWeathering", "weathered"]];
if (_colour == "") then { _colour = _machine getVariable [QGVAR(bodyColour), _defColour] };
if (_weathering == "") then { _weathering = _machine getVariable [QGVAR(bodyWeathering), _defWeathering] };
_colour = toLower _colour;
_weathering = toLower _weathering;
if !(_colour in getArray (_cfg >> QGVAR(bodyColours))) then { _colour = _defColour };
if !(_weathering in getArray (_cfg >> QGVAR(bodyWeatherings))) then { _weathering = _defWeathering };

_machine setObjectTexture [_index, format [getText (_cfg >> QGVAR(bodyTexture)), _colour, _weathering]];
_machine setObjectMaterial [_index, format [getText (_cfg >> QGVAR(bodyMaterial)), _weathering]];

// a new machine has no grime and only the early stickers yet (cigs_vending_hiddenWhenNew[])
private _textures = getArray (_cfg >> "hiddenSelectionsTextures");
{
    private _i = _selections find _x;
    if (_i >= 0) then {
        _machine setObjectTexture [_i, ["", _textures param [_i, ""]] select (_weathering != "new")];
    };
} forEach getArray (_cfg >> QGVAR(hiddenWhenNew));

_machine setVariable [QGVAR(bodyColour), _colour];
_machine setVariable [QGVAR(bodyWeathering), _weathering];
[_colour, _weathering]
