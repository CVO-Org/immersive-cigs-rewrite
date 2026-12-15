// Inspect view (#571): a window with the picture of a local camera that circles an enlarged local copy of the item.
// cigs_core_fnc_inspect_onLoad creates what's needed.
class GVAR(inspect) {
    idd = IDD_INSPECT;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(_this call FUNC(inspect_onLoad));
    onUnload = QUOTE(_this call FUNC(inspect_onUnload));
    class controlsBackground {
        // behind the picture
        class Background {
            idc = IDC_INSPECT_BACKGROUND;
            type = 0;
            style = 0;
            x = 0;
            y = 0;
            w = 0;
            h = 0;
            font = "RobotoCondensed";
            sizeEx = 0.04;
            text = "";
            colorText[] = { 1, 1, 1, 1 };
            colorBackground[] = { 0.28, 0.28, 0.29, 1 };
        };
    };
    class controls {};
};
