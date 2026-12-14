#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Per-frame update of the close-up view: ends it when the player died, took damage, moved away or left on a vehicle,
* or the machine is gone. Otherwise places the click areas over the machine (worldToScreen of its memory points and of
* the packs in its tray): the coin slot, the return knob and the coin return cup (#546; not on a free machine, the cup
* only with change in it), one button per column, each pack in the tray. The
* area under the mouse gets the hover frame and the tooltip; the info line shows the credit (and the fixed price).
*
* Arguments:
* 0: Display <DISPLAY> (the per-frame handler's arguments)
* 1: Handler ID <NUMBER>
*
* Return Value:
* None
*
* Example:
* [FUNC(view_update), 0, _display] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

params ["_display", "_handle"];

if (isNull _display) exitWith { [_handle] call CBA_fnc_removePerFrameHandler };

private _machine = missionNamespace getVariable [QGVAR(view_machine), objNull];
(missionNamespace getVariable [QGVAR(view_start), [getPosASL player, damage player]]) params ["_startPos", "_startDamage"];
if (
    isNull _machine
    || { !alive player }
    || { damage player > _startDamage }
    || { !isNull objectParent player }
    || { player distance2D ASLToAGL _startPos > 1 }
) exitWith { _display closeDisplay 2 };

private _cfg = configOf _machine;
(_machine call FUNC(getPrice)) params ["_item", "_amount"];
private _credit = _machine getVariable [VAR_CREDIT, 0];

// a rectangle on the screen around some world positions (AGL), [] when one is behind the camera
private _fnc_rect = {
    private _xs = [];
    private _ys = [];
    {
        private _screen = worldToScreen _x;
        if (_screen isEqualTo []) then { break };
        _xs pushBack (_screen select 0);
        _ys pushBack (_screen select 1);
    } forEach _this;
    if (count _xs < count _this) exitWith { [] };
    [selectMin _xs, selectMin _ys, selectMax _xs, selectMax _ys]
};
// around a memory point: half width and half height in metres, in the machine's front plane
private _fnc_memRect = {
    params ["_point", "_size"];
    _size params ["_w", "_h"];
    private _pos = _machine selectionPosition [_point, "Memory"];
    ([[-_w, 0, -_h], [_w, 0, -_h], [-_w, 0, _h], [_w, 0, _h]] apply { _machine modelToWorldVisual (_pos vectorAdd _x) }) call _fnc_rect
};

// [kind, column, rect, object]; the tray packs first, they win when areas overlap
private _areas = [];
{
    if (!isNull _x) then {
        (boundingBoxReal _x) params ["_min", "_max"];
        private _corners = [];
        {
            private _cx = _x;
            {
                private _cy = _x;
                { _corners pushBack ([_cx select 0, _cy select 1, _x select 2]) } forEach [_min, _max];
            } forEach [_min, _max];
        } forEach [_min, _max];
        private _object = _x;
        private _rect = (_corners apply { _object modelToWorldVisual _x }) call _fnc_rect;
        if (_rect isNotEqualTo []) then { _areas pushBack ["pack", _forEachIndex + 1, _rect, _object] };
    };
} forEach (_machine getVariable [VAR_TRAY, []]);

private _columns = getNumber (_cfg >> QGVAR(columns));
for "_i" from 1 to _columns do {
    private _rect = [format ["button_%1", _i], getArray (_cfg >> QGVAR(areaButton))] call _fnc_memRect;
    if (_rect isNotEqualTo []) then { _areas pushBack ["button", _i, _rect, objNull] };
};
if (_amount > 0) then {
    private _rect = ["coin_slot", getArray (_cfg >> QGVAR(areaCoin))] call _fnc_memRect;
    if (_rect isNotEqualTo []) then { _areas pushBack ["coin", 0, _rect, objNull] };
    if ((_machine getVariable [QGVAR(changeMode), CHANGE_COINS]) != CHANGE_NONE) then {
        _rect = ["return_button", getArray (_cfg >> QGVAR(areaReturn))] call _fnc_memRect;
        if (_rect isNotEqualTo []) then { _areas pushBack ["return", -1, _rect, objNull] };
    };
};
if ((_machine getVariable [VAR_RETURN, []]) isNotEqualTo []) then {
    private _rect = ["return_cup", getArray (_cfg >> QGVAR(areaCup))] call _fnc_memRect;
    if (_rect isNotEqualTo []) then { _areas pushBack ["change", -2, _rect, objNull] };
};
_display setVariable [QGVAR(areas), _areas];

// hover
private _frame = _display getVariable [QGVAR(frame), controlNull];
private _tooltip = _display getVariable [QGVAR(tooltip), controlNull];
getMousePosition params ["_mx", "_my"];
private _hover = _areas findIf {
    (_x select 2) params ["_x0", "_y0", "_x1", "_y1"];
    _mx >= _x0 && { _mx <= _x1 } && { _my >= _y0 } && { _my <= _y1 }
};

private _currency = _machine call FUNC(getCurrency);

if (_hover < 0) then {
    _frame ctrlShow false;
    _tooltip ctrlShow false;
} else {
    (_areas select _hover) params ["_kind", "_column", "_rect", "_object"];
    _rect params ["_x0", "_y0", "_x1", "_y1"];
    _frame ctrlSetPosition [_x0, _y0, _x1 - _x0, _y1 - _y0];
    _frame ctrlCommit 0;
    _frame ctrlShow true;

    private _text = switch (_kind) do {
        case "coin": { format [LLSTRING(tip_insert), _currency] };
        case "pack": { format [LLSTRING(tip_take), ((_object getVariable [QGVAR(pack), ""]) call FUNC(getPackInfo)) param [2, getText (configOf _object >> "displayName")]] };
        default { [player, _machine, _column] call FUNC(getText) };
    };
    _tooltip ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>", _text];
    _tooltip ctrlSetPosition [_mx + 0.02, _my + 0.03, 0.4, 0.045];
    _tooltip ctrlCommit 0;
    _tooltip ctrlSetPosition [_mx + 0.02, _my + 0.03, (ctrlTextWidth _tooltip) + 0.02, 0.045];
    _tooltip ctrlCommit 0;
    _tooltip ctrlShow true;
};

// info line: credit and price, how to leave
private _info = _display getVariable [QGVAR(info), controlNull];
// a fixed price says it here; with prices per item each knob's tooltip says its own (#546)
private _infoText = switch (true) do {
    case (_amount == 0): { LLSTRING(info_free) };
    case ((_machine getVariable [QGVAR(price), 0]) > 0): { format [LLSTRING(info_credit), FROM_CENTS(_credit) call FUNC(formatMoney), _amount call FUNC(formatMoney), _currency] };
    default { format [LLSTRING(info_creditOnly), FROM_CENTS(_credit) call FUNC(formatMoney), _currency] };
};
_info ctrlSetStructuredText parseText format ["<t align='center' size='0.9'>%1 · %2</t>", _infoText, LLSTRING(info_leave)];
