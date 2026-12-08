// Close-up view of a vending machine (#459): a transparent full-screen dialog over a local camera. It has no controls
// of its own: cigs_vending_fnc_view_onLoad creates the hover frame, the tooltip and the info line, and the click
// areas are rectangles over the machine's memory points, worked out every frame (cigs_vending_fnc_view_update).
class GVAR(view) {
    idd = IDD_VIEW;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(_this call FUNC(view_onLoad));
    onUnload = QUOTE(_this call FUNC(view_onUnload));
    class controlsBackground {};
    class controls {};
};
