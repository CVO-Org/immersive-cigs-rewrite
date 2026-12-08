#include "..\script_component.hpp"

/*
* Author: Zorn
* Paints a vending machine's body and sets its stickers: one of the colours (cigs_vending_bodyColours[]) at one of the
* weathering levels (cigs_vending_bodyWeatherings[]) of its config, and one of the sticker modes
* (cigs_vending_stickerModes[]). Sets the body's texture and material; a new machine also loses the grime over the
* sign and the plate (cigs_vending_hiddenWhenNew[]). The sprayed raven stays in every case.
* Sticker modes: "auto" - the early stickers on every machine, the rest (the sticker-bombed back) not on a new one;
* "none" - no stickers; "few" - only the early ones; "all" - all of them, a new machine too.
* Local effect: the 3DEN attributes "Colour", "Weathering" and "Stickers" run it on every machine. Each argument left
* "" keeps the machine's current value; an unknown name falls back to the config's default
* (cigs_vending_bodyDefault[], cigs_vending_stickerDefault).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Colour <STRING> (default: ""), one of the names in cigs_vending_bodyColours[], e.g. "red", "cream"
* 2: Weathering <STRING> (default: ""), one of cigs_vending_bodyWeatherings[]: "new", "light", "weathered"
* 3: Stickers <STRING> (default: ""), one of cigs_vending_stickerModes[]: "auto", "none", "few", "all"
*
* Return Value:
* [colour, weathering, stickers] set <ARRAY>, [] if the machine has no body
*
* Example:
* [cursorObject, "green"] call cigs_vending_fnc_setBody
* [cursorObject, "", "new"] call cigs_vending_fnc_setBody
* [cursorObject, "", "", "all"] call cigs_vending_fnc_setBody
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_colour", "", [""]], ["_weathering", "", [""]], ["_stickers", "", [""]]];

if (isNull _machine) exitWith { [] };

private _cfg = configOf _machine;
private _selections = getArray (_cfg >> "hiddenSelections");
private _index = _selections find "body";
if (_index < 0) exitWith { [] };

getArray (_cfg >> QGVAR(bodyDefault)) params [["_defColour", "red"], ["_defWeathering", "weathered"]];
private _defStickers = getText (_cfg >> QGVAR(stickerDefault));
if (_colour == "") then { _colour = _machine getVariable [QGVAR(bodyColour), _defColour] };
if (_weathering == "") then { _weathering = _machine getVariable [QGVAR(bodyWeathering), _defWeathering] };
if (_stickers == "") then { _stickers = _machine getVariable [QGVAR(stickers), _defStickers] };
_colour = toLower _colour;
_weathering = toLower _weathering;
_stickers = toLower _stickers;
if !(_colour in getArray (_cfg >> QGVAR(bodyColours))) then { _colour = _defColour };
if !(_weathering in getArray (_cfg >> QGVAR(bodyWeatherings))) then { _weathering = _defWeathering };
if !(_stickers in getArray (_cfg >> QGVAR(stickerModes))) then { _stickers = _defStickers };

_machine setObjectTexture [_index, format [getText (_cfg >> QGVAR(bodyTexture)), _colour, _weathering]];
_machine setObjectMaterial [_index, format [getText (_cfg >> QGVAR(bodyMaterial)), _weathering]];

private _textures = getArray (_cfg >> "hiddenSelectionsTextures");
private _show = {
    params ["_selection", "_visible"];
    private _i = _selections find _selection;
    if (_i >= 0) then {
        _machine setObjectTexture [_i, ["", _textures param [_i, ""]] select _visible];
    };
};

// a new machine has no grime yet (cigs_vending_hiddenWhenNew[])
{
    [_x, _weathering != "new"] call _show;
} forEach getArray (_cfg >> QGVAR(hiddenWhenNew));

// stickers: the early ones (cigs_vending_stickersFew) and the rest (cigs_vending_stickersMore)
[getText (_cfg >> QGVAR(stickersFew)), _stickers != "none"] call _show;
[getText (_cfg >> QGVAR(stickersMore)), _stickers == "all" || { _stickers == "auto" && { _weathering != "new" } }] call _show;

_machine setVariable [QGVAR(bodyColour), _colour];
_machine setVariable [QGVAR(bodyWeathering), _weathering];
_machine setVariable [QGVAR(stickers), _stickers];
[_colour, _weathering, _stickers]
