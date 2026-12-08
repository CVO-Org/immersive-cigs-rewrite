#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What a vending machine needs to sell a pack: its pack object (#458, a scope 2 child of cigs_base_packObject whose
* cigs_item is the pack), the texture for the window (the pack object's texture, on the shared pack atlas) and the
* brand's name for the tag and the tooltips. Only cigarette packs with a pack object can be sold: other items don't fit
* the window. The lookup is built on the first call and cached for the game session.
*
* Brand name: the magazine's cigs_vending_name, else cigs_vending >> names >> <pack>, else the pack's displayName.
*
* Arguments:
* 0: Pack magazine class <STRING>
*
* Return Value:
* [pack object class, window texture, brand name] <ARRAY>, [] when the pack can't be sold
*
* Example:
* "cigs_matelot_cigpack" call cigs_vending_fnc_getPackInfo
*
* Public: Yes
*/

params [["_pack", "", [""]]];

if (isNil QGVAR(packInfo)) then {
    private _map = createHashMap;
    private _objects = (format ["isText (_x >> '%1') && { getNumber (_x >> 'scope') == 2 }", QPVAR(item)]) configClasses (configFile >> "CfgVehicles");
    {
        private _item = toLower getText (_x >> QPVAR(item));
        private _magCfg = configFile >> "CfgMagazines" >> _item;
        if (
            isClass _magCfg
            && { !(_item in _map) }
            && { configName _x isKindOf [QEGVAR(base,packObject), configFile >> "CfgVehicles"] }
        ) then {
            private _name = getText (_magCfg >> QGVAR(name));
            if (_name isEqualTo "") then { _name = getText (configFile >> QUOTE(ADDON) >> "names" >> configName _magCfg) };
            if (_name isEqualTo "") then { _name = getText (_magCfg >> "displayName") };
            private _texture = getArray (_x >> "hiddenSelectionsTextures") param [0, ""];
            _map set [_item, [configName _x, _texture, _name]];
        };
    } forEach _objects;
    GVAR(packInfo) = _map;
};

+(GVAR(packInfo) getOrDefault [toLower _pack, []])
