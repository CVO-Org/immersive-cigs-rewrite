#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the inspect view (#571): a window with an enlarged copy of the item. The copy exists only on this machine, in a
* closed grey box far above a corner of the map, and a camera that circles it draws into the window (render to texture).
* With Picture-in-Picture off in the video options that isn't possible, then the camera takes the whole screen instead.
* cigs_core_fnc_inspect_update moves the camera and ends the view, cigs_core_fnc_inspect_onUnload cleans up.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Item, a CfgMagazines, CfgWeapons or CfgGlasses class <STRING>
* 2: In a window, false for the whole screen <BOOL> (default: is Picture-in-Picture on)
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

private _centre = INSPECT_POS;

private _object = [_item, _centre] call FUNC(inspect_createObject);
if (isNull _object) exitWith { false };

// the box: a plane on each side, twice, because a plane only shows from its front
private _objects = [_object];
{
    private _normal = _x;
    private _up = [ [0, 0, 1], [0, 1, 0] ] select (_normal select 2 != 0);
    {
        private _wall = createSimpleObject ["UserTexture10m_F", _centre, true];
        _wall setVectorDirAndUp [_normal vectorMultiply _x, _up];
        _wall setPosWorld (_centre vectorAdd (_normal vectorMultiply INSPECT_BOX_RADIUS));
        _wall setObjectTexture [0, INSPECT_BOX_TEXTURE];
        _objects pushBack _wall;
    } forEach [1, -1];
} forEach [ [1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1] ];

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

// worn items start from their side, everything else with its front to the camera
GVAR(inspect_view) = createHashMapFromArray [
    ["unit",    _unit],
    ["item",    _item],
    ["damage",  damage _unit],
    ["centre",  _centre],
    ["window",  _window],
    ["height",  [safeZoneH, INSPECT_ROWS * INSPECT_GRID_H] select _window],

    ["object",  _object],
    ["objects", _objects],
    ["light",   _light],
    ["camera",  _camera],

    ["azimuth", [180, 90] select ([_item] call FUNC(inspect_isWorn))],
    ["pitch",   0],
    ["fov",     INSPECT_FOV_START],
    ["pan",     [0, 0]],
    ["drag",    -1],
    ["mouse",   getMousePosition]
];
[] call FUNC(inspect_moveCamera);

if (isNull (createDialog [QGVAR(inspect), true])) exitWith {
    [] call FUNC(inspect_onUnload);
    false
};
true
