#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: drops a pack into a vending machine's tray, as a purchase does: creates the brand's pack object (#458),
* standing on the tray floor below the column (memory point tray_<column>), readable from the front, registers it
* in the column's tray spot (it blocks that column's button until someone takes it) and plays the drop sound.
* Doesn't check or change credit, stock or the spot: the caller does (cigs_vending_fnc_pressButton_server,
* cigs_vending_fnc_cvoPack_server).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Column <NUMBER> 1 = the viewer's leftmost
* 2: Pack magazine class <STRING>
*
* Return Value:
* The pack object <OBJECT>, objNull when the pack can't be sold (no pack object)
*
* Example:
* [_machine, 3, "cigs_voron_cigpack"] call cigs_vending_fnc_dispense
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_column", 0, [0]], ["_pack", "", [""]]];

if (!isServer || { isNull _machine } || { _column < 1 }) exitWith { objNull };
private _info = _pack call FUNC(getPackInfo);
if (_info isEqualTo []) exitWith { objNull };

private _spot = _machine modelToWorldWorld (_machine selectionPosition [format ["tray_%1", _column], "Memory"]);
private _object = createVehicle [_info select 0, [0, 0, 0], [], 0, "CAN_COLLIDE"];
// its top to the machine's back, so a customer in front reads the pack (and what lies on it) the right way up
_object setVectorDirAndUp [(vectorDir _machine) vectorMultiply -1, vectorUp _machine];
_object setPosWorld (_spot vectorAdd [0, 0, 0.002 - ((boundingBoxReal _object) select 0 select 2)]);
_object setVariable [QGVAR(machine), _machine, true];
_object setVariable [QGVAR(pack), _pack, true];

private _tray = +(_machine getVariable [VAR_TRAY, []]);
_tray set [_column - 1, _object];
_machine setVariable [VAR_TRAY, _tray, true];

// free matches or a lighter (#464) lie on the pack, taken along with it (cigs_core_fnc_pickup_take_server)
private _free = _machine call FUNC(getFreeLighter);
if (_free isNotEqualTo "") then {
    private _extra = createVehicle [_free + "Object", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    private _height = ((boundingBoxReal _object) select 1 select 2) - ((boundingBoxReal _extra) select 0 select 2);
    _extra attachTo [_object, [0, 0, _height + 0.001]];
    // lengthwise on the pack: the matchbook and the lighters already lie like the packs (long side along the model's
    // y, the top forward); the landscape boxes (matches, Storm Matches) are wider than long, so they turn a quarter,
    // their right side to the pack's top, the label reading up along the pack
    private _bb = boundingBoxReal _extra;
    if (((_bb select 1 select 0) - (_bb select 0 select 0)) > ((_bb select 1 select 1) - (_bb select 0 select 1))) then {
        _extra setVectorDirAndUp [[-1, 0, 0], [0, 0, 1]];
    };
};

[_machine, "soundDrop"] call FUNC(playSound);
_object
