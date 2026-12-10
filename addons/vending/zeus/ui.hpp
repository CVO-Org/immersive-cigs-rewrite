// The Zeus windows of the vending machines: Configure (settings and Restock) and Brands (the brand per column). Each is
// one of Bohemia's attributes windows (RscDisplayAttributes: title, OK and Cancel, its layout script) with one
// attribute: a field group with a row per field, label left, field right. Its script (ui\cigs_vending_zeus_RscAttribute*
// -> cigs_vending_zeus_fnc_attribute*) fills the fields when the window opens and applies them on OK.
// filterAttributes = 0: Zeus opens the window when a module is placed (BIS_fnc_curatorObjectPlaced).

class RscText;
class RscEdit;
class RscCombo;
class RscXSliderH;
class RscCheckBox;
class RscButton;
class RscControlsGroup;
class RscControlsGroupNoScrollbars;
// declarations only (the same parents as in A3_Ui_F_Curator), so the windows below can inherit its parts
class RscDisplayAttributes {
    class Controls {
        class Background;
        class Title;
        class Content: RscControlsGroup {
            class controls;
        };
        class ButtonOK;
        class ButtonCancel;
    };
};

// one row: the label (with the tooltip) and the field, row N from 0 at the top
#define ROW(NAME,N,IDC,LABEL_IDC,FIELD,LABEL,TOOLTIP) \
    class DOUBLES(NAME,label): RscText { \
        idc = LABEL_IDC; \
        text = LABEL; \
        tooltip = TOOLTIP; \
        x = 0; \
        y = QUOTE(N * ROW_H * GRID_H); \
        w = QUOTE(10 * GRID_W); \
        h = QUOTE(GRID_H); \
        colorBackground[] = {0, 0, 0, 0.5}; \
    }; \
    class NAME: FIELD { \
        idc = IDC; \
        tooltip = TOOLTIP; \
        x = QUOTE(10.1 * GRID_W); \
        y = QUOTE(N * ROW_H * GRID_H); \
        w = QUOTE(15.9 * GRID_W); \
        h = QUOTE(GRID_H); \
    }
#define ROW_CONFIGURE(NAME,N,FIELD,LABEL,TOOLTIP) ROW(NAME,N,IDC_CONFIGURE + 1 + N,-1,FIELD,LABEL,TOOLTIP)
// a section heading across the whole row, in the colour of the window's title
#define HEADING(NAME,N,TEXT) \
    class NAME: RscText { \
        idc = -1; \
        text = TEXT; \
        x = 0; \
        y = QUOTE(N * ROW_H * GRID_H); \
        w = QUOTE(26 * GRID_W); \
        h = QUOTE(GRID_H); \
        colorBackground[] = { \
            "(profileNamespace getVariable ['GUI_BCG_RGB_R', 0.13])", \
            "(profileNamespace getVariable ['GUI_BCG_RGB_G', 0.54])", \
            "(profileNamespace getVariable ['GUI_BCG_RGB_B', 0.21])", \
            0.5 \
        }; \
    }

// a fill button of the Brands window, K from 0 (left) to 4, five in a row
#define BUTTON_FILL(NAME,K,TEXT,TOOLTIP) \
    class NAME: RscButton { \
        idc = IDC_BRANDS_BUTTONS + K; \
        text = TEXT; \
        tooltip = TOOLTIP; \
        x = QUOTE(K * 5.22 * GRID_W); \
        y = QUOTE(ROW_H * GRID_H); \
        w = QUOTE(5 * GRID_W); \
        h = QUOTE(GRID_H); \
        sizeEx = QUOTE(0.8 * GRID_H); \
    }

// Configure: the module "Configure", ZEN's context menu, a double-click
class GVAR(RscDisplayConfigure): RscDisplayAttributes {
    scriptName = QGVAR(RscDisplayConfigure);
    scriptPath = QUOTE(SUBADDON);
    onLoad = "['onLoad', _this, 'cigs_vending_zeus_RscDisplayConfigure', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    onUnload = "['onUnload', _this, 'cigs_vending_zeus_RscDisplayConfigure', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    filterAttributes = 0;

    // A dialog only creates the controls its own Controls class lists (inherited ones aren't created), so every part
    // is listed again, in Bohemia's order: the layout script measures from the background and moves the buttons
    class Controls: Controls {
        class Background: Background {};
        class Title: Title {};
        class Content: Content {
            class controls: controls {
                class GVAR(RscAttributeConfigure): RscControlsGroupNoScrollbars {
                    // Bohemia's attribute framework: the script runs on "onLoad", on OK ("confirmed") and "onUnload"
                    onSetFocus = "[_this, 'cigs_vending_zeus_RscAttributeConfigure', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initCuratorAttribute')";
                    idc = IDC_CONFIGURE;
                    x = 0;
                    y = 0;
                    w = QUOTE(26 * GRID_W);
                    h = QUOTE(ROWS_CONFIGURE * ROW_H * GRID_H);

                    class Controls {
                        HEADING(appearance,0,CSTRING(section_appearance));
                        ROW_CONFIGURE(bodyColour,1,RscCombo,CSTRING(bodyColour),CSTRING(bodyColour_tooltip));
                        ROW_CONFIGURE(bodyWeathering,2,RscCombo,CSTRING(bodyWeathering),CSTRING(bodyWeathering_tooltip));
                        ROW_CONFIGURE(stickers,3,RscCombo,CSTRING(stickers),CSTRING(stickers_tooltip));
                        ROW_CONFIGURE(plateText,4,RscEdit,CSTRING(plateText),CSTRING(plateText_tooltip));
                        ROW_CONFIGURE(signText,5,RscEdit,CSTRING(signText),CSTRING(signText_tooltip));
                        HEADING(sales,6,CSTRING(section_payment));
                        ROW_CONFIGURE(payment,7,RscCombo,CSTRING(payment),CSTRING(payment_tooltip));
                        ROW_CONFIGURE(payItem,8,RscEdit,CSTRING(payItem),CSTRING(payItem_tooltip));
                        ROW_CONFIGURE(price,9,RscXSliderH,CSTRING(price),CSTRING(price_tooltip));
                        // the price slider is narrower: its value stands to the right of it
                        class price_value: RscText {
                            idc = IDC_PRICE_VALUE;
                            style = 2;
                            x = QUOTE(24.1 * GRID_W);
                            y = QUOTE(9 * ROW_H * GRID_H);
                            w = QUOTE(1.9 * GRID_W);
                            h = QUOTE(GRID_H);
                            colorBackground[] = {0, 0, 0, 0.5};
                        };
                        ROW_CONFIGURE(freeLighter,10,RscCombo,CSTRING(freeLighter),CSTRING(freeLighter_tooltip));
                        ROW_CONFIGURE(restock,11,RscCombo,CSTRING(zeus_restock),CSTRING(zeus_restock_tooltip));
                    };
                };
            };
        };
        class ButtonOK: ButtonOK {};
        class ButtonCancel: ButtonCancel {};
    };
};

// Brands: the module "Brands", ZEN's context menu
class GVAR(RscDisplayBrands): RscDisplayAttributes {
    scriptName = QGVAR(RscDisplayBrands);
    scriptPath = QUOTE(SUBADDON);
    onLoad = "['onLoad', _this, 'cigs_vending_zeus_RscDisplayBrands', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    onUnload = "['onUnload', _this, 'cigs_vending_zeus_RscDisplayBrands', 'cigs_vending_zeus'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";
    filterAttributes = 0;

    // A dialog only creates the controls its own Controls class lists (inherited ones aren't created), so every part
    // is listed again, in Bohemia's order: the layout script measures from the background and moves the buttons
    class Controls: Controls {
        class Background: Background {};
        class Title: Title {};
        class Content: Content {
            class controls: controls {
                class GVAR(RscAttributeBrands): RscControlsGroupNoScrollbars {
                    // Bohemia's attribute framework: the script runs on "onLoad", on OK ("confirmed") and "onUnload".
                    // No onSetFocus here: creating the column rows would set it off before they exist. The window's
                    // script starts it once the rows are there (ui\cigs_vending_zeus_RscDisplayBrands.sqf).
                    idc = IDC_BRANDS;
                    x = 0;
                    y = 0;
                    w = QUOTE(26 * GRID_W);
                    h = QUOTE(ROWS_BRANDS * ROW_H * GRID_H);

                    class Controls {
                        // the column rows follow below these, created when the window opens (cigs_vending_zeus_fnc_createBrandRows)
                        class globalDefault_label: RscText {
                            idc = -1;
                            text = CSTRING(globalDefault);
                            tooltip = CSTRING(globalDefault_tooltip);
                            x = 0;
                            y = 0;
                            w = QUOTE(10 * GRID_W);
                            h = QUOTE(GRID_H);
                            colorBackground[] = {0, 0, 0, 0.5};
                        };
                        class globalDefault: RscCheckBox {
                            idc = IDC_BRANDS_DEFAULT;
                            tooltip = CSTRING(globalDefault_tooltip);
                            x = QUOTE(10.1 * GRID_W);
                            y = 0;
                            w = QUOTE(GRID_W);
                            h = QUOTE(GRID_H);
                        };
                        BUTTON_FILL(fillRegional,0,CSTRING(brand_regional),CSTRING(zeus_fill_regional_tooltip));
                        BUTTON_FILL(fillInternational,1,CSTRING(brand_international),CSTRING(zeus_fill_international_tooltip));
                        BUTTON_FILL(fillMixed,2,CSTRING(zeus_fill_mixed),CSTRING(zeus_fill_mixed_tooltip));
                        BUTTON_FILL(fillRandom,3,CSTRING(brand_random),CSTRING(zeus_fill_random_tooltip));
                        BUTTON_FILL(fillReset,4,CSTRING(zeus_fill_reset),CSTRING(zeus_fill_reset_tooltip));
                    };
                };
            };
        };
        class ButtonOK: ButtonOK {};
        class ButtonCancel: ButtonCancel {};
    };
};
