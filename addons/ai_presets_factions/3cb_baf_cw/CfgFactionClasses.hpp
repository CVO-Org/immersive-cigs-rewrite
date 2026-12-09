// Faction presets for the 3CB BAF Woodland Cold War optional: Embassy, the British brand of the 1970s-80s, instead of the
// 1990s Lambert & Butler pack of the modern 3CB BAF factions (presets_3cb_baf), then the filler.
// cigs_lighters[] is left out, so the lighter pool of the Cold War era (cigs_era) is used.

#define BAF_PACKS PVAR(packs)[] = { QEGVAR(embassy,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(morley,cigpack) }

class CfgFactionClasses {
    class UK3CB_BAF_Faction_Army_Woodland_CW { BAF_PACKS; PVAR(era) = "coldwar"; };
    class UK3CB_BAF_Faction_Navy_Woodland_CW { BAF_PACKS; PVAR(era) = "coldwar"; };
    class UK3CB_BAF_Faction_Airforce_Woodland_CW { BAF_PACKS; PVAR(era) = "coldwar"; };
};
