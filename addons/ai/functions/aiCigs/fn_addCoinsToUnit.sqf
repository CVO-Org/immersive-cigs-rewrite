#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Gives an AI unit that carries packs a few coins for the vending machines (#550), added to its uniform.
*
* A roll of the CBA setting "Coin probability" (cigs_ai_set_aiCigs_coinChance, default 25%, 0 = never),
* then a random 1 to "Max coins" (cigs_ai_set_aiCigs_coinMax, default 3) of the coin from fn_getCoinItem.
* Only called for units that got packs from AI Cigs or came with their own (fn_addCigItemsToUnit, fn_processQueue).
*
* Nothing happens when the unit has no uniform or there is no coin to give.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Coins added <NUMBER>
*
* Example:
* [_unit] call cigs_ai_fnc_addCoinsToUnit
*
* Public: No
*/

params [ [ "_unit", objNull, [objNull] ] ];

if ( isNull _unit ) exitWith { 0 };

private _uniformContainer = uniformContainer _unit;
if ( isNull _uniformContainer ) exitWith { 0 };

if ( random 1 >= missionNamespace getVariable [ QSET(aiCigs_coinChance), 0.25 ] ) exitWith { 0 };

private _item = [_unit] call FUNC(getCoinItem);
if ( _item isEqualTo "" ) exitWith { 0 };

private _amount = 1 + floor random ( 1 max round ( missionNamespace getVariable [ QSET(aiCigs_coinMax), 3 ] ) );

// The vending coin is a magazine with one round per coin; an item from another mod goes in as items
if ( isClass ( configFile >> "CfgMagazines" >> _item ) ) then {
    _uniformContainer addMagazineCargoGlobal [ _item, _amount ];
} else {
    _uniformContainer addItemCargoGlobal [ _item, _amount ];
};

_amount
