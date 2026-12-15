#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts the inspect view's camera and its light where the view's azimuth, pitch, pan and zoom say (#571).
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call cigs_core_fnc_inspect_moveCamera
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

private _target = (_view get "centre") vectorAdd (_right vectorMultiply _panX) vectorAdd (_up vectorMultiply _panY);
private _position = _target vectorAdd (_back vectorMultiply INSPECT_DISTANCE);

private _camera = _view get "camera";
_camera setPosASL _position;
_camera setVectorDirAndUp [_dir, _up];
_camera camSetFov (_view get "fov");
_camera camCommit 0;

// over the viewer's left shoulder, so the side in view is always lit
(_view get "light") setPosASL (_position vectorAdd (_right vectorMultiply -1.2) vectorAdd (_up vectorMultiply 1.2));
