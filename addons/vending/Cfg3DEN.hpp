// Eden Editor event handlers (#464): a newly placed machine gets a random look once (cigs_vending_fnc_edenEvent).
// Loading, pasting, undo and redo bring machines back with their look: they block the roll for a moment. Loading a
// mission also moves the old Packs and Custom packs values into the Brands columns.
#define EDEN_EVENT(EVENT) QUOTE(if (!isNil QQFUNC(edenEvent)) then { [ARR_2(EVENT,_this)] call FUNC(edenEvent) })

class Cfg3DEN {
    // the controls of the machine's attributes (CfgVehicles.hpp)
    class Attributes {
        class Default;
        class Title: Default {
            class Controls;
        };
        class Combo: Title {
            class Controls: Controls {
                class Title;
                class Value;
            };
        };
        // a Brands column: Regional, International, Random, Empty and every brand, with pictures and descriptions
        // (cigs_vending_fnc_edenBrand); the label says "Column N"
        class GVAR(brand): Combo {
            attributeLoad = QUOTE([ARR_4('load',_this,_value,_config)] call FUNC(edenBrand));
            attributeSave = QUOTE([ARR_2('save',_this)] call FUNC(edenBrand));
            class Controls: Controls {
                class Title: Title {
                    idc = 101;
                };
                class Value: Value {};
            };
        };
        // not shown: keeps a value saved in the mission (the old Packs and Custom packs)
        class GVAR(hidden): Default {
            h = 0;
            attributeLoad = "_this setVariable ['cigs_vending_value', _value]";
            attributeSave = "_this getVariable 'cigs_vending_value'";
            class Controls {};
        };
    };
    class EventHandlers {
        class ADDON {
            OnEditableEntityAdded = EDEN_EVENT('added');
            OnMissionLoad = EDEN_EVENT('load');
            OnMissionNew = EDEN_EVENT('block');
            OnPaste = EDEN_EVENT('block');
            OnPasteUnitOrig = EDEN_EVENT('block');
            OnUndo = EDEN_EVENT('block');
            OnRedo = EDEN_EVENT('block');
            OnMissionPreviewEnd = EDEN_EVENT('block');
            OnTerrainNew = EDEN_EVENT('block');
        };
        // one Global Defaults module per mission (cigs_vending_fnc_edenDefaults)
        class GVAR(defaults) {
            OnEditableEntityAdded = QUOTE(if (!isNil QQFUNC(edenDefaults)) then { _this call FUNC(edenDefaults) });
        };
    };
};
