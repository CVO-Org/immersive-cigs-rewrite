#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the close-up view of a vending machine for the player: a local camera at the memory point "view", looking at
* "view_target", and the transparent click dialog (cigs_vending_view). Esc, moving away, taking damage or the machine
* going away ends it (cigs_vending_fnc_view_update), and closing the dialog removes the camera.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* Opened <BOOL>
*
* Example:
* cursorObject call cigs_vending_fnc_view_open
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (!hasInterface || { isNull _machine } || { !isNull (missionNamespace getVariable [QGVAR(view_camera), objNull]) }) exitWith { false };

private _camera = "camera" camCreate (_machine modelToWorldVisual (_machine selectionPosition ["view", "Memory"]));
_camera camSetTarget (_machine modelToWorldVisual (_machine selectionPosition ["view_target", "Memory"]));
_camera camSetFov (getNumber (configOf _machine >> QGVAR(viewFov)) max 0.1);
_camera cameraEffect ["internal", "back"];
_camera camCommit 0;
showCinemaBorder false;

missionNamespace setVariable [QGVAR(view_camera), _camera];
missionNamespace setVariable [QGVAR(view_machine), _machine];
missionNamespace setVariable [QGVAR(view_start), [getPosASL player, damage player]];

if (isNull (createDialog [QGVAR(view), true])) exitWith {
    _camera cameraEffect ["terminate", "back"];
    camDestroy _camera;
    missionNamespace setVariable [QGVAR(view_camera), objNull];
    false
};
true
