#include "..\script_component.hpp"

/*
* Author: Zorn
* The machine a Zeus window is for: the window's target itself (ZEN's context menu, a double-click without ZEN) or the
* machine its module was placed on (attached by Zeus, BIS_fnc_curatorAttachObject). Without a machine the window
* closes, with a Zeus message (the module then deletes itself).
*
* Arguments:
* 0: Target: the machine or the module <OBJECT>
* 1: The window <DISPLAY>
*
* Return Value:
* The machine <OBJECT>, objNull when there is none
*
* Example:
* [_module, _display] call cigs_vending_zeus_fnc_getMachine
*
* Public: No
*/

params [["_target", objNull, [objNull]], ["_display", displayNull, [displayNull]]];

private _machine = if (_target isKindOf QEGVAR(vending,machine_base)) then {
    _target
} else {
    _target getVariable ["bis_fnc_curatorAttachObject_object", objNull]
};

if (isNull _machine || { !(_machine isKindOf QEGVAR(vending,machine_base)) }) exitWith {
    [objNull, LLSTRING(zeus_noMachine)] call BIS_fnc_showCuratorFeedbackMessage;
    // not from inside the window's onLoad
    [{ _this closeDisplay 2 }, _display] call CBA_fnc_execNextFrame;
    objNull
};

_machine
