#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Makes a unit, AI or player, smoke (or suck) right away (#162): gives it a pack (and a lighter), puts a cigarette
* from that pack into its facewear or NVG slot and lights it up - no lighter needed, no fire source.
*
* Can be called on any machine. A "SIDE" pack is resolved on the server (the pack tables only exist there), the rest
* runs where the unit is local; the request is sent there when needed.
*
* - Slot: a free facewear slot is used first, then a free NVG slot. When both are taken, the item in the given slot is
*   moved into the inventory (or onto the ground when there's no room) and put back once the unit stops smoking.
* - Already a cigarette/lollipop in the facewear or NVG slot: that one is lit, no new one is taken from the pack.
* - No room for the pack: the cigarette goes straight into the slot, without the pack.
* - No room for the lighter: it goes on the ground.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Pack classname, "SIDE" (a pack AI Cigs would give the unit, the NIL pack when there is none) or "RANDOM" <STRING>
*    (default: "SIDE")
* 2: Lighter classname to add, "RANDOM" or "" for none <STRING> (default: "")
* 3: Slot to clear when facewear and NVG are both taken - "GOGGLES", "HMD" or "RANDOM" <STRING> (default: "GOGGLES")
* 4: Add the unit to Dynamic AI Smoking afterwards, AI only <BOOL> (default: false)
*
* Return Value:
* Where the unit is local and the pack is known: true when the unit is smoking or sucking now.
* Otherwise: true when the request was sent to the server / the unit's machine, the result is not known yet.
* false: null or not a man, dead, already smoking/sucking, mouth covered (cigs_coversMouth), unknown pack class,
* or (where local) the unit couldn't start. <BOOL>
*
* Example:
* [_unit] call cigs_api_fnc_makeUnitSmoke
* [_unit, "cigs_morley_cigpack", "cigs_matches_standard", "HMD", true] call cigs_api_fnc_makeUnitSmoke
*
* Public: Yes
*/

params [
    [ "_unit",                  objNull,  [objNull] ],
    [ "_pack",                  "SIDE",   [""]      ],
    [ "_lighter",               "",       [""]      ],
    [ "_slot",                  "GOGGLES", [""]     ],
    [ "_addToDynamicSmoking",   false,    [false]   ]
];

if ( isNull _unit || { !(_unit isKindOf "CAManBase") } || { !alive _unit } ) exitWith { false };
if ( _unit getVariable [QPVAR(isConsuming), false] isNotEqualTo false ) exitWith { false };
if ( [_unit] call EFUNC(core,isMouthCovered) ) exitWith { false };

// "SIDE" is resolved on the server: the pack tables (API, module, defaults) only exist there
if ( _pack isEqualTo "SIDE" && { !isServer } ) exitWith {
    [QGVAR(EH_makeUnitSmoke), [_unit, _pack, _lighter, _slot, _addToDynamicSmoking]] call CBA_fnc_serverEvent;
    true
};

_pack = switch (_pack) do {
    case "SIDE": {
        private _packs = [_unit] call EFUNC(ai,getCigItems);
        [selectRandom _packs, QEGVAR(nil,cigpack)] select (_packs isEqualTo [])
    };
    case "RANDOM": { selectRandom (["PACKAGES"] call EFUNC(core,getAllItems)) };
    default { _pack };
};
if ( getNumber (configFile >> "CfgMagazines" >> _pack >> QPVAR(isPack)) != 1 ) exitWith { false };

if ( _lighter isEqualTo "RANDOM" ) then { _lighter = selectRandom (["LIGHTERS"] call EFUNC(core,getAllItems)); };
if ( _slot isEqualTo "RANDOM" ) then { _slot = selectRandom ["GOGGLES", "HMD"]; };
if !( _slot in ["GOGGLES", "HMD"] ) then { _slot = "GOGGLES"; };

if !( local _unit ) exitWith {
    [QGVAR(EH_makeUnitSmoke), [_unit, _pack, _lighter, _slot, _addToDynamicSmoking], _unit] call CBA_fnc_targetEvent;
    true
};

[_unit, _pack, _lighter, _slot, _addToDynamicSmoking] call FUNC(makeUnitSmoke_local)
