// The Global Defaults window: the vending addon's module Global Defaults in Zeus (its curatorInfoType), placed anywhere.
// What column N sells on every machine on Global Default (cigs_vending_zeus_fnc_attributeDefaults). Kept apart from the
// machine windows (ui.hpp): its own IDCs, the fill buttons on top, then a row per column created when it opens.

#include "defaults_defines.hpp"

// a fill button, K from 0 (left) to 4, five in the top row
#define BUTTON_DEFAULTS(NAME,K,TEXT,TOOLTIP) \
    class NAME: RscButton { \
        idc = IDC_DEFAULTS_BUTTONS + K; \
        text = TEXT; \
        tooltip = TOOLTIP; \
        x = QUOTE(K * 5.22 * GRID_W); \
        y = 0; \
        w = QUOTE(5 * GRID_W); \
        h = QUOTE(GRID_H); \
        sizeEx = QUOTE(0.8 * GRID_H); \
    }

class GVAR(RscDisplayDefaults): RscDisplayAttributes {
    scriptName = QGVAR(RscDisplayDefaults);
    scriptPath = QUOTE(SUBADDON);
    onLoad = "['onLoad', _this, 'cigs_vending_zeus_RscDisplayDefaults', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    onUnload = "['onUnload', _this, 'cigs_vending_zeus_RscDisplayDefaults', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    filterAttributes = 0;

    // A dialog only creates the controls its own Controls class lists, so every part is listed again, in Bohemia's
    // order: the layout script measures from the background and moves the buttons
    class Controls: Controls {
        class Background: Background {};
        class Title: Title {};
        class Content: Content {
            class controls: controls {
                class GVAR(RscAttributeDefaults): RscControlsGroupNoScrollbars {
                    // No onSetFocus: creating the column rows would set it off before they exist. The window's script
                    // starts the attribute script once the rows are there (ui\cigs_vending_zeus_RscDisplayDefaults.sqf).
                    idc = IDC_DEFAULTS;
                    x = 0;
                    y = 0;
                    w = QUOTE(26 * GRID_W);
                    h = QUOTE(ROWS_DEFAULTS * ROW_H * GRID_H);

                    class Controls {
                        BUTTON_DEFAULTS(fillNotSet,0,CSTRING(brand_notSet),CSTRING(zeus_fill_notSet_tooltip));
                        BUTTON_DEFAULTS(fillRegional,1,CSTRING(brand_regional),CSTRING(zeus_fill_regional_tooltip));
                        BUTTON_DEFAULTS(fillInternational,2,CSTRING(brand_international),CSTRING(zeus_fill_international_tooltip));
                        BUTTON_DEFAULTS(fillMixed,3,CSTRING(zeus_fill_mixed),CSTRING(zeus_fill_mixed_tooltip));
                        BUTTON_DEFAULTS(fillRandom,4,CSTRING(brand_random),CSTRING(zeus_fill_random_tooltip));
                    };
                };
            };
        };
        class ButtonOK: ButtonOK {};
        class ButtonCancel: ButtonCancel {};
    };
};
