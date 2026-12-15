// Inspect view (#571): a transparent full-screen dialog over a local camera that circles an enlarged local copy of the
// item. It has no controls of its own: cigs_core_fnc_inspect_onLoad creates the two text lines and the mouse handlers.
class GVAR(inspect) {
    idd = IDD_INSPECT;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(_this call FUNC(inspect_onLoad));
    onUnload = QUOTE(_this call FUNC(inspect_onUnload));
    class controlsBackground {};
    class controls {};
};
