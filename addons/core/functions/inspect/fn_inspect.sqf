#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the inspect view (#571): a window with the item. A model of its own is shown as a 3D control, which is sharp and
* always lit the same. A control can't take textures, so worn items and models that brands share are shown another way:
* an enlarged copy, only on this machine, in a closed grey box far above a corner of the map, and a camera that circles
* it and draws into the window (render to texture). With Picture-in-Picture off in the video options that isn't possible,
* then this camera takes the whole screen instead.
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

private _cfg = _item call CBA_fnc_getItemConfig;
private _model = getText (_cfg >> "model");
private _file = (_model splitString "\/") select -1;
private _worn = [_item] call FUNC(inspect_isWorn);
private _textured = getArray (_cfg >> "hiddenSelectionsTextures") isNotEqualTo []
    && { isClass (configFile >> "CfgVehicles" >> format [QPVAR(inspect_%1), (_file splitString ".") param [0, ""]]) };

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

if (!_worn && !_textured) exitWith {
    // only to measure the model
    private _object = createSimpleObject [_model, INSPECT_POS, true];
    (0 boundingBoxReal _object) params ["_min", "_max"];
    deleteVehicle _object;
    private _longest = selectMax (_max vectorDiff _min);
    if (_longest < 0.001) exitWith { false };

    _view set ["model",   _model];
    _view set ["longest", _longest];
    _view set ["middle",  (_min vectorAdd _max) vectorMultiply 0.5];
    _view set ["fovMin",  INSPECT_FOV_FULL];    // a 3D control isn't cut off at the edge of the window
    _view set ["window",  true];
    _view set ["height",  INSPECT_ROWS * INSPECT_GRID_H];
    GVAR(inspect_view) = _view;

    if (isNull (createDialog [QGVAR(inspect), true])) exitWith {
        [] call FUNC(inspect_onUnload);
        false
    };
    true
};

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

_view set ["object",  _object];
_view set ["objects", _objects];
_view set ["centre",  _centre];
_view set ["light",   _light];
_view set ["camera",  _camera];
_view set ["fovMin",  INSPECT_FOV_MIN];
_view set ["window",  _window];
_view set ["height",  [safeZoneH, INSPECT_ROWS * INSPECT_GRID_H] select _window];
GVAR(inspect_view) = _view;
[] call FUNC(inspect_show);

if (isNull (createDialog [QGVAR(inspect), true])) exitWith {
    [] call FUNC(inspect_onUnload);
    false
};
true
