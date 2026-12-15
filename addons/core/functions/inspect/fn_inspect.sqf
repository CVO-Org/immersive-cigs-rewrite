#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the inspect view (#571): a window with the item. It's an enlarged copy, only on this machine, in a closed grey box
* far above a corner of the map, and a camera that circles it and draws into the window (render to texture). With
* Picture-in-Picture off in the video options that isn't possible, then this camera takes the whole screen instead.
* cigs_core_fnc_inspect_update turns the item and ends the view, cigs_core_fnc_inspect_onUnload cleans up.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Item, a CfgMagazines, CfgWeapons or CfgGlasses class <STRING>
* 2: Camera's picture in a window, false for the whole screen <BOOL> (default: is Picture-in-Picture on)
*
* Return Value:
* Opened <BOOL>
*
* Example:
* [player, "cigs_marlboro_cigpack"] call cigs_core_fnc_inspect
*
* Public: No
*/

params [ ["_unit", objNull, [objNull]], ["_item", "", [""]], ["_window", isPiPEnabled, [true]] ];

if (
    !hasInterface
    || { !isNil QGVAR(inspect_view) }
    || { !(lifeState _unit in ["HEALTHY", "INJURED"]) }
    || { !([_item] call FUNC(canInspect)) }
) exitWith { false };

private _worn = [_item] call FUNC(inspect_isWorn);

// lying items face north and are seen a little from the side and above, worn items exactly from their side
private _view = createHashMapFromArray [
    ["unit",    _unit],
    ["item",    _item],
    ["damage",  damage _unit],
    ["objects", []],

    ["azimuth", [180 + INSPECT_START_TURN, 90] select _worn],
    ["pitch",   [INSPECT_START_PITCH, 0] select _worn],
    ["fov",     INSPECT_FOV_START],
    ["pan",     [0, 0]],
    ["drag",    -1],
    ["mouse",   getMousePosition]
];

private _centre = INSPECT_POS;
private _object = [_item, _centre] call FUNC(inspect_createObject);
if (isNull _object) exitWith { false };

// the box: a plane on each side, twice, because a plane only shows from its front. It turns with the camera
// (cigs_core_fnc_inspect_show), so that only one side is behind the item and no corner
private _objects = [_object];
private _walls = [];
for "_i" from 1 to 12 do {
    private _wall = createSimpleObject ["UserTexture10m_F", _centre, true];
    _wall setObjectTexture [0, INSPECT_BOX_TEXTURE];
    _walls pushBack _wall;
};
_objects append _walls;

private _light = "#lightpoint" createVehicleLocal (ASLToAGL _centre);
_light setLightDayLight true;
// soft: mostly ambient, little direct light
_light setLightColor [0.3, 0.29, 0.28];
_light setLightAmbient [0.7, 0.7, 0.7];
_light setLightIntensity 250;
_light setLightAttenuation [0, 0, 0, 1];
_objects pushBack _light;

private _camera = "camera" camCreate (ASLToAGL _centre);
if (_window) then {
    _camera cameraEffect ["internal", "back", INSPECT_R2T];
} else {
    _camera cameraEffect ["internal", "back"];
    showCinemaBorder false;
};

_view set ["object",  _object];
_view set ["objects", _objects];
_view set ["centre",  _centre];
_view set ["walls",   _walls];
_view set ["light",   _light];
_view set ["camera",  _camera];
_view set ["window",  _window];
_view set ["height",  [safeZoneH, INSPECT_ROWS * INSPECT_GRID_H] select _window];
GVAR(inspect_view) = _view;
[] call FUNC(inspect_show);

if (isNull (createDialog [QGVAR(inspect), true])) exitWith {
    [] call FUNC(inspect_onUnload);
    false
};
true
