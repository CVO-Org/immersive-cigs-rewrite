#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Shows the item of the inspect view the way its azimuth, pitch, pan and zoom say (#571): moves the camera and its light,
* or turns the 3D control.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call cigs_core_fnc_inspect_show
*
* Public: No
*/

if (isNil QGVAR(inspect_view)) exitWith {};

private _view = GVAR(inspect_view);
private _azimuth = _view get "azimuth";
private _pitch = _view get "pitch";
(_view get "pan") params ["_panX", "_panY"];

// azimuth 0: camera south of the item, looking north
private _back = [(sin _azimuth) * cos _pitch, -(cos _azimuth) * cos _pitch, sin _pitch];
private _right = [cos _azimuth, sin _azimuth, 0];
private _dir = _back vectorMultiply -1;
private _up = _right vectorCrossProduct _dir;

if ("control" in _view) exitWith {
    // the item lies with its front to the north and its top up, as the camera would see it: right, away, up
    private _toScreen = { [_this vectorDotProduct _right, _this vectorDotProduct _dir, _this vectorDotProduct _up] };
    private _modelDir = [0, 0, 1] call _toScreen;
    private _modelUp = [0, 1, 0] call _toScreen;
    private _modelSide = _modelDir vectorCrossProduct _modelUp;

    private _fill = 1 / (1.5 * INSPECT_DISTANCE * (_view get "fov"));        // part of the picture's height, like the camera
    private _size = _fill * (_view get "height");
    private _perMetre = _size / (_view get "longest");

    // the model turns around its own origin: move its middle to the middle of the window. It can be moved up to the
    // window's edge, and zoomed in, when it's larger than the window (a 3D control isn't cut off there), until its own
    // edge is in the window
    (_view get "middle") params ["_middleX", "_middleY", "_middleZ"];
    private _offset = (_modelSide vectorMultiply _middleX) vectorAdd (_modelDir vectorMultiply _middleY) vectorAdd (_modelUp vectorMultiply _middleZ);
    private _room = abs (1 / _fill - 1) / 2;
    _panX = -_room max _panX min _room;
    _panY = -_room max _panY min _room;
    _view set ["pan", [_panX, _panY]];

    private _control = _view get "control";
    (_view get "middleOfWindow") params ["_x", "_y"];
    _control ctrlSetModelDirAndUp [_modelDir, _modelUp];
    _control ctrlSetModelScale (_perMetre * INSPECT_CONTROL_DEPTH / INSPECT_CONTROL_SIZE);
    _control ctrlSetPosition [
        _x - (_panX * _size + (_offset select 0) * _perMetre) / pixelH * pixelW,
        INSPECT_CONTROL_DEPTH,
        _y + _panY * _size + (_offset select 2) * _perMetre
    ];
};

private _target = (_view get "centre") vectorAdd (_right vectorMultiply _panX) vectorAdd (_up vectorMultiply _panY);
private _position = _target vectorAdd (_back vectorMultiply INSPECT_DISTANCE);

private _camera = _view get "camera";
_camera setPosASL _position;
_camera setVectorDirAndUp [_dir, _up];
_camera camSetFov (_view get "fov");
_camera camCommit 0;

// over the viewer's left shoulder, so the side in view is always lit
(_view get "light") setPosASL (_position vectorAdd (_right vectorMultiply -1.2) vectorAdd (_up vectorMultiply 1.2));
