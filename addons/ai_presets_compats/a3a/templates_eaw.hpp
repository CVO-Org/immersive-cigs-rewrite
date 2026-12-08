// East Asia War (EAW) Antistasi templates (EAW_Base, a child of IFA_Base, basepath Templates\Templates\EAW):
// China in the 1930s and 40s. Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself,
// so no EAW or IFA dependency is needed.
//
// - Era first: WW2-look brands only, a modern terrain preset would hand out the wrong era.
// - IJA (Invaders): Golden Bat, the cheap everyday Japanese cigarette of the time. Japan sold it as Kinshi from 1940 to
//   1949; Golden Bat stands in for it.
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).

class EAW_Base;

// ---------------------------------------------------------------------------- IJA (Invaders)
// Imperial Japanese Army
class EAW_IJA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(golden_bat,cigpack) };
};
