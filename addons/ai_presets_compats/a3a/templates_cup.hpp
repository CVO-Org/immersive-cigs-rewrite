// CUP Antistasi templates (CUP_Base, basepath Templates\Templates\CUP).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no CUP dependency is needed.
//
// - Only the SLA so far; the other CUP templates still get the terrain and default presets.
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).

class CUP_Base;

// ---------------------------------------------------------------------------- Sahrani
// SLA (Invaders): the communist, Soviet-backed north of Sahrani. Its own state brand Bagango, then the Eastern Bloc filler.
class CUP_SLA : CUP_Base {
    PVAR(packs)[] = { QEGVAR(bagango,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
};
