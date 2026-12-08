// Project RACS Antistasi templates (PRACS_RACS_Base, PRACS_SLA_Base, basepath Templates\Templates\PRACS).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no PRACS dependency is needed.
//
// - The SLA templates take the CUP SLA list: the north's own state brand Bagango, then the Eastern Bloc filler.
//   The temperate variants inherit from the arid ones.
// - The Revolutionary Guards are the regime's elite: Apollo Soyuz, the better Soviet import, before Kosmos.
// - RACS (the south) has no entry yet and gets the terrain preset of Sahrani (Ducados).
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).

class PRACS_SLA_Base;

// ---------------------------------------------------------------------------- Sahrani (Invaders)
// SLA Arid, and SLA Temperate through inheritance
class SLA_Arid : PRACS_SLA_Base {
    PVAR(packs)[] = { QEGVAR(bagango,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
};
// SLA Guards Arid, and SLA Guards Temperate through inheritance
class SLA_Rev_Guards_Arid : PRACS_SLA_Base {
    PVAR(packs)[] = { QEGVAR(bagango,cigpack), QEGVAR(apollo,cigpack), QEGVAR(kosmos,cigpack) };
};
