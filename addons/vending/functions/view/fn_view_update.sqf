#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Per-frame update of the close-up view: ends it when the player died, took damage, moved away or left on a vehicle,
* or the machine is gone. Otherwise places the click areas over the machine (worldToScreen of its memory points and of
* the packs in its tray): the coin slot (not on a free machine), one button per column, each pack in the tray. The
* area under the mouse gets the hover frame and the tooltip; the info line shows the credit and the price.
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

private _itemName = {
    private _isMagazine = isClass (configFile >> "CfgMagazines" >> _item);
    private _name = getText (configFile >> (["CfgWeapons", "CfgMagazines"] select _isMagazine) >> _item >> "displayName");
    [_name, _item] select (_name isEqualTo "")
};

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
        case "coin": { format [LLSTRING(tip_insert), call _itemName] };
        case "pack": { format [LLSTRING(tip_take), ((_object getVariable [QGVAR(pack), ""]) call FUNC(getPackInfo)) param [2, getText (configOf _object >> "displayName")]] };
        default {
            private _pack = (_machine getVariable [VAR_SLOTS, []]) param [_column - 1, ""];
            private _name = (_pack call FUNC(getPackInfo)) param [2, ""];
            private _left = (_machine getVariable [VAR_STOCK, []]) param [_column - 1, -1];
            ([player, _machine, _column, false] call FUNC(canPress)) params ["", "_reason"];
            switch (_reason) do {
                case "empty": { LLSTRING(tip_empty) };
                case "soldOut": { format [LLSTRING(tip_soldOut), _name] };
                case "tray": { format [LLSTRING(tip_tray), _name] };
                case "credit": { format [LLSTRING(tip_credit), _name] };
                default { [format [LLSTRING(tip_left), _name, _left], _name] select (_left < 0) };
            };
        };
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
private _infoText = if (_amount == 0) then { LLSTRING(info_free) } else { format [LLSTRING(info_credit), _credit, _amount, call _itemName] };
_info ctrlSetStructuredText parseText format ["<t align='center' size='0.9'>%1 · %2</t>", _infoText, LLSTRING(info_leave)];
