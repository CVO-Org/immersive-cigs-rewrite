// TMT Antistasi templates (TMT_Base, basepath Templates\Templates\TMT): the Turkish Military mod.
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no TMT dependency is needed.
//
// - Turkish Army (Occupants) smokes Samsun, the everyday Tekel cigarette, first, then Marlboro and Camel,
//   the Western brands sold everywhere in Turkey. No tiers: the template's loadouts are one army.
// - TMT has no rebel, civilian or police template; those get the terrain preset of the map (see fn_getPresets).

class TMT_Base;

// ---------------------------------------------------------------------------- Turkey (Occupants)
class TMT_Turkish_Army : TMT_Base {
    PVAR(packs)[] = { QEGVAR(samsun,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack) };
};
