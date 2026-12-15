#include "..\..\script_component.hpp"

/*
* Author: Zorn
* onUnload of the inspect view (#571): gives the player's view back, removes the camera, the item, the box and the light,
* and goes back to the inventory when the view was opened from there.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* (onUnload of cigs_core_inspect)
*
* Public: No
*/

if (isNil QGVAR(inspect_view)) exitWith {};

private _view = GVAR(inspect_view);
GVAR(inspect_view) = nil;

if ("pfh" in _view)     then { [_view get "pfh"] call CBA_fnc_removePerFrameHandler };
if ("woundEH" in _view) then { ["ace_medical_woundReceived", _view get "woundEH"] call CBA_fnc_removeEventHandler };

if ("camera" in _view) then {
    private _camera = _view get "camera";
    // without the name it would end the pictures of other mods' cameras as well
    if (_view get "window") then {
        _camera cameraEffect ["terminate", "back", INSPECT_R2T];
    } else {
        _camera cameraEffect ["terminate", "back"];
    };
    camDestroy _camera;
};

{ deleteVehicle _x } forEach (_view get "objects");

// the same container as before: the crate, the vehicle or the ground
if ("inventory" in _view) then {
    [
        { isNull findDisplay IDD_INSPECT },
        {
            params ["_unit", "_container"];
            if (lifeState _unit in ["HEALTHY", "INJURED"] && { !dialog }) then { _unit action ["Gear", _container] };
        },
        [_view get "unit", _view get "inventory"],
        2
    ] call CBA_fnc_waitUntilAndExecute;
};
