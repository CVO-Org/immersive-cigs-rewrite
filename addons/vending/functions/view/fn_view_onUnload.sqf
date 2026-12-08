#include "..\..\script_component.hpp"

/*
* Author: Zorn
* onUnload of the close-up view dialog: stops the per-frame update and gives the player's view back.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* (onUnload of cigs_vending_view)
*
* Public: No
*/

if (!isNil QGVAR(view_pfh)) then {
    [GVAR(view_pfh)] call CBA_fnc_removePerFrameHandler;
    GVAR(view_pfh) = nil;
};

private _camera = missionNamespace getVariable [QGVAR(view_camera), objNull];
if (!isNull _camera) then {
    _camera cameraEffect ["terminate", "back"];
    camDestroy _camera;
};
GVAR(view_camera) = nil;
GVAR(view_machine) = nil;
GVAR(view_start) = nil;
