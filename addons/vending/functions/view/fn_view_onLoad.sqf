#include "..\..\script_component.hpp"

/*
* Author: Zorn
* onLoad of the close-up view dialog: creates the hover frame, the tooltip and the info line, catches the mouse
* clicks (cigs_vending_fnc_view_click) and starts the per-frame update (cigs_vending_fnc_view_update), which places
* the click areas over the machine and ends the view when needed.
*
* Arguments:
* 0: Display <DISPLAY>
*
* Return Value:
* None
*
* Example:
* (onLoad of cigs_vending_view)
*
* Public: No
*/

params ["_display"];

private _frame = _display ctrlCreate ["ctrlStaticFrame", -1];
_frame ctrlSetTextColor [1, 0.85, 0.35, 0.9];
_frame ctrlShow false;
_frame ctrlCommit 0;

private _tooltip = _display ctrlCreate ["ctrlStructuredText", -1];
_tooltip ctrlSetBackgroundColor [0, 0, 0, 0.7];
_tooltip ctrlShow false;
_tooltip ctrlCommit 0;

private _info = _display ctrlCreate ["ctrlStructuredText", -1];
_info ctrlSetBackgroundColor [0, 0, 0, 0.5];
_info ctrlSetPosition [safeZoneX + safeZoneW * 0.3, safeZoneY + safeZoneH - 0.08, safeZoneW * 0.4, 0.05];
_info ctrlCommit 0;

_display setVariable [QGVAR(frame), _frame];
_display setVariable [QGVAR(tooltip), _tooltip];
_display setVariable [QGVAR(info), _info];
_display setVariable [QGVAR(areas), []];

_display displayAddEventHandler ["MouseButtonDown", { _this call FUNC(view_click) }];

GVAR(view_pfh) = [FUNC(view_update), 0, _display] call CBA_fnc_addPerFrameHandler;
