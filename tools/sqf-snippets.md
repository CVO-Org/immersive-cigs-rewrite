# SQF snippets

Debug console snippets used while working on the mod, so they don't have to be written again. Paste one into the debug console (Escape menu, with the Advanced Developer Tools from the launch profiles, or the vanilla console in the editor) and press **Local Exec**, unless the snippet says server.

The longer ones write to the RPT with a `[cigs][...]` prefix: filter the RPT for that prefix, strip it, and paste the lines into a spreadsheet. Most also copy their result to the clipboard (`copyToClipboard` only works on the local machine, not on a dedicated server).

Add a snippet here whenever you write a new one for the debug console.

## Terrains

### Current terrain and its terrain preset

```sqf
[worldName, getText (configFile >> "CfgWorlds" >> worldName >> "description"), configSourceMod (configFile >> "CfgWorlds" >> worldName), [] call cigs_ai_fnc_getTerrainPacks]
```

Returns the worldName (the class name in `addons/ai_presets_terrains/terrainPacks.hpp`), the display name, the mod it comes from and the packs of its terrain preset. The packs are `nil` when the terrain has no entry; classnames of brands that aren't loaded are dropped.

### Every loaded terrain

The same as `.hemtt/missions/autotest.VR/tests/terrains.sqf`, which runs at the start of the autotest mission. Launch with `hemtt launch terrains autotest` for the candidate terrains.

```sqf
private _worlds = ("getText (_x >> 'worldName') != ''" configClasses (configFile >> "CfgWorlds")) apply {
    [configName _x, getText (_x >> "description"), configSourceMod _x, configSourceAddonList _x, isClass (configFile >> "cigs_terrainPacks" >> configName _x)]
};
_worlds sort true;
diag_log text "[cigs][terrains] worldName;name;mod;addons;terrainPreset";
{
    _x params ["_class", "_name", "_mod", "_addons", "_hasPreset"];
    diag_log text format ["[cigs][terrains] %1;%2;%3;%4;%5", _class, _name, _mod, _addons joinString ",", _hasPreset];
} forEach _worlds;
copyToClipboard ((_worlds select { !(_x select 4) } apply { format ["%1 - %2 (%3)", _x select 0, _x select 1, _x select 2] }) joinString endl);
format ["%1 terrains, %2 without a terrain preset (copied)", count _worlds, { !(_x select 4) } count _worlds]
```

Logs every terrain; the clipboard gets only the terrains without a terrain preset. `mod` is `A3` for the base game, otherwise the mod folder (for example `@Bornholm`, or the workshop ID).

## Factions

### Every faction class

Logs every faction in `CfgFactionClasses`, as the starting point for faction presets. Start with the mods or CDLCs you want (`hemtt launch factions`, `rhs` or `3cb`).

```sqf
private _sideNames = ["EAST", "WEST", "GUER", "CIV"];
private _men = createHashMap;
private _vehicles = createHashMap;
{
    private _faction = getText (_x >> "faction");
    if (_faction != "") then {
        private _map = [_vehicles, _men] select ((configName _x) isKindOf "CAManBase");
        _map set [_faction, (_map getOrDefault [_faction, 0]) + 1];
    };
} forEach ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgVehicles"));

private _rows = ("true" configClasses (configFile >> "CfgFactionClasses")) apply {
    private _side = getNumber (_x >> "side");
    private _parent = inheritsFrom _x;
    [
        configSourceMod _x,
        configName _x,
        getText (_x >> "displayName"),
        _sideNames param [_side, str _side],
        ["", configName _parent] select !isNull _parent,
        (configSourceAddonList _x) param [0, ""],
        str isArray (_x >> "cigs_packs"),
        str (_men getOrDefault [configName _x, 0]),
        str (_vehicles getOrDefault [configName _x, 0])
    ]
};
_rows sort true;
diag_log text "[cigs][factions] mod;class;displayName;side;parent;sourceAddon;hasCigsPacks;men;vehicles";
{ diag_log text ("[cigs][factions] " + (_x joinString ";")) } forEach _rows;
format ["%1 factions listed in the RPT", count _rows]
```

- `parent`: the parent class, which a preset has to declare. Empty when there is none.
- `sourceAddon`: the CfgPatches class that defines the faction, the one for `requiredAddons[]`.
- `men` / `vehicles`: editor-placeable (scope 2) classes of the faction. A faction with 0 men has no infantry and needs no preset.

### Factions of one mod

```sqf
("configSourceMod _x == 'vn'" configClasses (configFile >> "CfgFactionClasses")) apply { [configName _x, getText (_x >> "displayName")] }
```

Replace `vn` with the mod folder that `configSourceMod` returns (`vn` is S.O.G. Prairie Fire, `A3` the base game).

## AI presets

### What a unit gets, and from where

Look at a unit and run:

```sqf
private _unit = cursorObject;
[typeOf _unit, faction _unit, side group _unit, [_unit] call cigs_ai_fnc_getConfigPresets, [_unit] call cigs_ai_fnc_getCigItems]
```

Returns the unit class, its faction, its side, the unit class and faction presets (a hashmap with `packs`, `lighters` and `packsExtra`, empty when none apply) and the packs the unit would get now, from whichever level decides (see `fn_getCigItems.sqf` for the order).

### The faction preset as written in config

```sqf
getArray (configFile >> "CfgFactionClasses" >> faction cursorObject >> "cigs_packs")
```

Unlike `getConfigPresets`, this keeps classnames of brands that aren't loaded.

### Default presets per side

```sqf
[] call cigs_ai_fnc_getDefaultPacks
```

A hashmap per side; pass `"WEST"`, `"EAST"`, `"GUER"` or `"CIV"` for one side.

### Antistasi: templates and what nearby units get

**Server Exec**: the loaded templates (`A3A_Occ_template` etc.) only exist on the server. Look up the result in the server RPT.

```sqf
private _templates = ["Occ", "Inv", "Reb", "Civ"] apply { [_x, missionNamespace getVariable [format ["A3A_%1_template", _x], ""]] };
diag_log text format ["[cigs][a3a] templates %1", _templates];
diag_log text "[cigs][a3a] class;unitType;presets;packs";
{
    diag_log text format ["[cigs][a3a] %1;%2;%3;%4", typeOf _x, _x getVariable ["unitType", ""], [_x] call cigs_ai_fnc_getConfigPresets, [_x] call cigs_ai_fnc_getCigItems];
} forEach ((allPlayers select 0) nearEntities ["CAManBase", 300] select { !isPlayer _x });
```

Logs the loaded template per role, then each AI unit within 300 m of the first player: its class, its Antistasi `unitType` (role and tier), the template presets and the packs it would get now. Empty presets mean the template has no entry for that tier, so the unit gets the terrain or default presets.

## Brands and items

### Every loaded pack

```sqf
private _packs = ("getNumber (_x >> 'cigs_isPack') == 1 && { getNumber (_x >> 'scope') > 0 }" configClasses (configFile >> "CfgMagazines")) apply { configName _x };
copyToClipboard (_packs joinString endl);
_packs
```

### Is a brand loaded?

```sqf
["cleopatra", "belomorkanal"] apply { [_x, isClass (configFile >> "CfgPatches" >> ("cigs_" + _x)), isClass (configFile >> "CfgMagazines" >> ("cigs_" + _x + "_cigpack"))] }
```

Per brand: the addon is loaded, and its pack exists.

### Where a config class comes from

```sqf
private _cfg = configFile >> "CfgMagazines" >> "cigs_cleopatra_cigpack";
[configSourceMod _cfg, configSourceAddonList _cfg]
```

The mod folder and every addon that defines or changes the class. Useful to see whether a compat addon touched it.

## Litter (planned addon)

Tests for the ground butts of the planned `litter` addon: does the facewear model sit right on the ground, and can ACE interaction reach simple objects. Run them in the editor (Play Scenario) with ACE loaded.

### Stage-4 model on the ground

Places the Marlboro stage-4 cigarette and the stage-4 cigar as simple objects 1.5 m in front of you, with their texture and the unlit material on both selections, plus a small yellow sphere at the exact spot where each one should lie.

```sqf
private _items = [["CfgGlasses", "cigs_marlboro_cig4"], ["CfgGlasses", "cigs_cigars_cigar4"]];
private _result = [];
{
    _x params ["_cfgRoot", "_class"];
    private _cfg = configFile >> _cfgRoot >> _class;
    if (!isClass _cfg) then { _result pushBack [_class, "class not found"]; continue };
    private _pos = player getRelPos [1.5, -15 + 30 * _forEachIndex];
    _pos set [2, 0];
    private _posASL = ATLToASL _pos;

    private _obj = createSimpleObject [getText (_cfg >> "model"), _posASL, true];
    _obj setPosASL _posASL;
    _obj setVectorUp surfaceNormal _pos;
    // the facewear models sit about 0.63 m above and 0.13 m behind their origin (mouth height on the head):
    // shift the origin so the geometry lies on the spot
    (boundingBoxReal _obj) params ["_min", "_max"];
    private _center = (_min vectorAdd _max) vectorMultiply 0.5;
    _obj setPosASL (_posASL vectorDiff (_obj vectorModelToWorld [_center select 0, _center select 1, _min select 2]));
    private _textures = getArray (_cfg >> "hiddenSelectionsTextures");
    { _obj setObjectTexture [_forEachIndex, _x] } forEach _textures;
    private _rvmat = getArray (_cfg >> "hiddenSelectionsMaterials") param [0, ""];  // the unlit one; the second is the glowing tip
    if (_rvmat != "") then { { _obj setObjectMaterial [_forEachIndex, _rvmat] } forEach _textures };

    private _marker = createSimpleObject ["Sign_Sphere10cm_F", _posASL, true];
    _marker setObjectTexture [0, "#(argb,8,8,3)color(1,1,0,1)"];

    missionNamespace setVariable [format ["cigs_test_litter_%1", _forEachIndex], [_obj, _marker]];
    _result pushBack [_class, "boundingCenter", boundingCenter _obj, "boundingBoxReal", boundingBoxReal _obj, "textures", getObjectTextures _obj];
} forEach _items;
diag_log text format ["[cigs][litter] %1", _result];
copyToClipboard str _result;
_result
```

What the autotest spike showed (2026-12-07, #456):
- The facewear models are offset: `boundingBoxReal` of `cig4.p3d` is about 0.62–0.64 m up and 0.11–0.15 m back from the origin, `cigar4.p3d` the same. Placed at its origin, the cigarette floats at mouth height. The shift in the snippet fixes that: the lowest point then sits at 0.000 m and the cigarette lies next to the sphere. The litter addon still gets ground models of its own, re-centred on the butt, because ACE action points, `setVectorUp` on slopes and `getPos` all act on the origin (#456).
- A simple object made from the model path has no texture slots: `getObjectTextures` returns `[]` and the cigarette shows the grey placeholder. The ground butt needs a CfgVehicles class with `hiddenSelections[] = {"Camo", "CamoB"}`.

Remove the test objects:

```sqf
{ { deleteVehicle _x } forEach (missionNamespace getVariable [format ["cigs_test_litter_%1", _x], []]) } forEach [0, 1];
```

### ACE interaction on simple objects

Places three cans in a row 2 m in front of you and gives each one the same ACE object action, "Pick up (test)":
1. a simple object from a model path, as the ground butt would be (no class, `typeOf` is empty),
2. a simple object from a class name,
3. a normal object (`createVehicle`).

```sqf
private _cls = "Land_Can_V3_F";
private _model = getText (configFile >> "CfgVehicles" >> _cls >> "model");
private _objects = [];
{
    private _pos = player getRelPos [2, -20 + 20 * _forEachIndex];
    _pos set [2, 0];
    private _obj = switch (_x) do {
        case "simple (model)": { createSimpleObject [_model, ATLToASL _pos, true] };
        case "simple (class)": { createSimpleObject [_cls, ATLToASL _pos, true] };
        default { private _o = createVehicle [_cls, _pos, [], 0, "CAN_COLLIDE"]; _o enableSimulation false; _o };
    };
    _obj setPosATL _pos;
    private _action = [
        "cigs_test_pickup", format ["Pick up (test): %1", _x], "",
        { params ["_target", "_player", "_label"]; hint format ["ACE action works on: %1", _label]; deleteVehicle _target },
        { true }, {}, _x, [0, 0, 0], 2
    ] call ace_interact_menu_fnc_createAction;
    [_obj, 0, [], _action] call ace_interact_menu_fnc_addActionToObject;
    _objects pushBack _obj;
} forEach ["simple (model)", "simple (class)", "normal"];
cigs_test_aceObjects = _objects;
private _result = _objects apply { [typeOf _x, isSimpleObject _x, _x in nearestObjects [player, ["All"], 13]] };
diag_log text format ["[cigs][litter] typeOf;isSimpleObject;inNearestObjects %1", _result];
_result
```

Hold the ACE interact key (Windows key) and look at each can, left to right: simple (model), simple (class), normal. An action you can use deletes its can and shows which one it was.

The return value shows, per can, `typeOf`, `isSimpleObject` and whether `nearestObjects [player, ["All"], 13]` finds it. ACE's interaction menu collects its targets with exactly that call (`ace_interact_menu_fnc_renderActionPoints`), so a can that isn't found there can't get an ACE action.

What the autotest spike showed (2026-12-07, #456): `nearestObjects` finds neither kind of simple object, only the normal one, so simple objects can't get ACE actions. Opening the menu by script (`ace_interact_menu_fnc_keyDown`) found no action even on the normal can, so checking this needs the real key, by hand.

Remove the leftover cans:

```sqf
{ deleteVehicle _x } forEach (missionNamespace getVariable ["cigs_test_aceObjects", []]);
```

## Vending machines

### Four machines in front of the player

```sqf
// vending machines 4 m in front of the player, facing them: red new, light, weathered, and one turned round (the sticker-bombed back)
{
    _x params ["_colour", "_level", "_turn"];
    private _pos = player modelToWorld [(_forEachIndex - 1.5) * 1.2, 4, 0];
    _pos set [2, 0];
    private _obj = createVehicle ["cigs_vending_machine_pole", _pos, [], 0, "CAN_COLLIDE"];
    _obj setDir (getDir player + 180 + _turn);
    _obj setPosATL _pos;
    [_obj, _colour, _level] call cigs_vending_fnc_setBody;
} forEach [["red", "new", 0], ["cream", "light", 0], ["green", "weathered", 0], ["blue", "weathered", 180]];
```

One pole machine per weathering level, the last one turned round to show the back. `cigs_vending_fnc_setBody [machine, colour, weathering]` paints any machine; `cursorObject` works as the machine.
