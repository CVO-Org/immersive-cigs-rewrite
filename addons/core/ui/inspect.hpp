// Inspect view (#571): a window with the item, either as a 3D control or, for models that need the item's textures, as the
// picture of a local camera that circles an enlarged local copy. cigs_core_fnc_inspect_onLoad creates what's needed.
class GVAR(inspect_object) {
    idc = IDC_INSPECT_OBJECT;
    type = 80;
    model = "\A3\Weapons_F\empty.p3d";
    x = 0.5;
    y = 0.5;
    z = INSPECT_CONTROL_DEPTH;
    xBack = 0.5;
    yBack = 0.5;
    zBack = INSPECT_CONTROL_DEPTH;
    inBack = 0;
    enableZoom = 0;
    zoomDuration = 0.001;
    scale = 1;
    direction[] = { 0, 0, 1 };
    up[] = { 0, -1, 0 };
};

class GVAR(inspect) {
    idd = IDD_INSPECT;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(_this call FUNC(inspect_onLoad));
    onUnload = QUOTE(_this call FUNC(inspect_onUnload));
    class controlsBackground {
        // behind the 3D control, anything created by script lies in front of it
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
