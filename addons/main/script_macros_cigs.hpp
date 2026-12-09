#define QPATH_TEXTURE QPATHTOF(data\texture.paa)
#define QPATH_MODEL_CIGPACK QPATHTOF(data\cigpack.p3d)

#define QPATH_BASE_RVMAT QPATHTOEF(base,data\texture.rvmat)
#define QPATH_BASE_RVMAT_LIT QPATHTOEF(base,data\texture_lit.rvmat)

#define QPATH_BASE_MODEL_CIG0 QPATHTOEF(base,data\cig0.p3d)
#define QPATH_BASE_MODEL_CIG1 QPATHTOEF(base,data\cig1.p3d)
#define QPATH_BASE_MODEL_CIG2 QPATHTOEF(base,data\cig2.p3d)
#define QPATH_BASE_MODEL_CIG3 QPATHTOEF(base,data\cig3.p3d)
#define QPATH_BASE_MODEL_CIG4 QPATHTOEF(base,data\cig4.p3d)

// Filterless cigarettes: the same texture layout, paper only, 56 mm down to 20 mm
#define QPATH_BASE_MODEL_NOFILTER_CIG0 QPATHTOEF(base,data\cig_nofilter0.p3d)
#define QPATH_BASE_MODEL_NOFILTER_CIG1 QPATHTOEF(base,data\cig_nofilter1.p3d)
#define QPATH_BASE_MODEL_NOFILTER_CIG2 QPATHTOEF(base,data\cig_nofilter2.p3d)
#define QPATH_BASE_MODEL_NOFILTER_CIG3 QPATHTOEF(base,data\cig_nofilter3.p3d)
#define QPATH_BASE_MODEL_NOFILTER_CIG4 QPATHTOEF(base,data\cig_nofilter4.p3d)

// Slim cigarettes: the same texture layout, 70 % as thick, the paper 25 % longer (about 100 mm)
#define QPATH_BASE_MODEL_SLIM_CIG0 QPATHTOEF(base,data\cig_slim0.p3d)
#define QPATH_BASE_MODEL_SLIM_CIG1 QPATHTOEF(base,data\cig_slim1.p3d)
#define QPATH_BASE_MODEL_SLIM_CIG2 QPATHTOEF(base,data\cig_slim2.p3d)
#define QPATH_BASE_MODEL_SLIM_CIG3 QPATHTOEF(base,data\cig_slim3.p3d)
#define QPATH_BASE_MODEL_SLIM_CIG4 QPATHTOEF(base,data\cig_slim4.p3d)

// Papirosy: the filter part of the texture is a 60 mm cardboard tube, pinched at the mouth; about 99 mm
#define QPATH_BASE_MODEL_PAPIROSA_CIG0 QPATHTOEF(base,data\cig_papirosa0.p3d)
#define QPATH_BASE_MODEL_PAPIROSA_CIG1 QPATHTOEF(base,data\cig_papirosa1.p3d)
#define QPATH_BASE_MODEL_PAPIROSA_CIG2 QPATHTOEF(base,data\cig_papirosa2.p3d)
#define QPATH_BASE_MODEL_PAPIROSA_CIG3 QPATHTOEF(base,data\cig_papirosa3.p3d)
#define QPATH_BASE_MODEL_PAPIROSA_CIG4 QPATHTOEF(base,data\cig_papirosa4.p3d)

// Cigars: shared models and materials, each brand brings data\cigars\cigar_co.paa
#define QPATH_TEXTURE_CIGAR QPATHTOF(data\cigars\cigar_co.paa)
#define QPATH_BASE_RVMAT_CIGAR QPATHTOEF(base,data\cigar.rvmat)
#define QPATH_BASE_RVMAT_CIGAR_LIT QPATHTOEF(base,data\cigar_lit.rvmat)
#define QPATH_BASE_MODEL_CIGAR0 QPATHTOEF(base,data\cigar0.p3d)
#define QPATH_BASE_MODEL_CIGAR1 QPATHTOEF(base,data\cigar1.p3d)
#define QPATH_BASE_MODEL_CIGAR2 QPATHTOEF(base,data\cigar2.p3d)
#define QPATH_BASE_MODEL_CIGAR3 QPATHTOEF(base,data\cigar3.p3d)
#define QPATH_BASE_MODEL_CIGAR4 QPATHTOEF(base,data\cigar4.p3d)

// Butts (#456): models of their own, lying on the ground (tools\gear_icons\butt_models.py), with the texture layout
// of their shape, so a brand only brings its texture. Four variants each (butt_<shape>_1..4.p3d): the item uses the
// first, the litter addon's ground objects (cigs_litter_butt_<shape>_<n>) all four.
#define QPATH_BASE_MODEL_BUTT_FILTER QPATHTOEF(base,data\butts\butt_filter_1.p3d)
#define QPATH_BASE_MODEL_BUTT_SLIM QPATHTOEF(base,data\butts\butt_slim_1.p3d)
#define QPATH_BASE_MODEL_BUTT_FILTERLESS QPATHTOEF(base,data\butts\butt_filterless_1.p3d)
#define QPATH_BASE_MODEL_BUTT_PAPIROSA QPATHTOEF(base,data\butts\butt_papirosa_1.p3d)
#define QPATH_BASE_MODEL_BUTT_CIGAR QPATHTOEF(base,data\butts\butt_cigar_1.p3d)

// Pickup objects (CfgVehicles, #458): a static object with a "Take" action that gives the brand's item.
// One line per brand addon, inside its CfgVehicles: PACK_OBJECT(cigpack); gives cigs_<brand>_packObject,
// the base pack model with the brand's data\texture.paa; "Take" gives cigs_<brand>_cigpack.
#define PACK_OBJECT(ITEM) \
    class EGVAR(base,packObject); \
    class GVAR(packObject): EGVAR(base,packObject) { \
        scope = 2; \
        scopeCurator = 2; \
        displayName = CSTRING(ITEM); \
        author = CSTRING(author); \
        hiddenSelectionsTextures[] = {QPATH_TEXTURE}; \
        PVAR(item) = QGVAR(ITEM); \
    }

// The same for a brand with its own data\texture.rvmat (its cigpack.p3d points at it instead of the base one)
#define PACK_OBJECT_RVMAT(ITEM) \
    class EGVAR(base,packObject); \
    class GVAR(packObject): EGVAR(base,packObject) { \
        scope = 2; \
        scopeCurator = 2; \
        displayName = CSTRING(ITEM); \
        author = CSTRING(author); \
        hiddenSelectionsTextures[] = {QPATH_TEXTURE}; \
        hiddenSelectionsMaterials[] = {QPATHTOF(data\texture.rvmat)}; \
        PVAR(item) = QGVAR(ITEM); \
    }

// The same for a cigar brand's box: cigs_<brand>_boxObject, the base cigar box model with the brand's box texture,
// cigars and box material (data\cigarbox_5\cigarbox_5_co.paa, data\cigars\cigar_co.paa, data\cigarbox_5\cigarbox_5.rvmat).
#define CIGARBOX_OBJECT(ITEM) \
    class EGVAR(cigars,boxObject); \
    class GVAR(boxObject): EGVAR(cigars,boxObject) { \
        scope = 2; \
        scopeCurator = 2; \
        displayName = CSTRING(ITEM); \
        author = CSTRING(author_cigarbox_5); \
        hiddenSelectionsTextures[] = {QPATHTOF(data\cigarbox_5\cigarbox_5_co.paa), QPATH_TEXTURE_CIGAR}; \
        hiddenSelectionsMaterials[] = {QPATHTOF(data\cigarbox_5\cigarbox_5.rvmat)}; \
        PVAR(item) = QGVAR(ITEM); \
    }

// Butt (CfgWeapons, #456): what's left of a finished cigarette, cigs_<brand>_butt. One line per brand addon, inside its
// CfgWeapons, with the butt model of the brand's shape and its type (filter, filterless, papirosa; what
// field-stripping leaves):
//   BUTT(QPATH_BASE_MODEL_BUTT_FILTER,filter);    BUTT(QPATH_BASE_MODEL_BUTT_FILTERLESS,filterless);
//   BUTT(QPATH_BASE_MODEL_BUTT_SLIM,filter);      BUTT(QPATH_BASE_MODEL_BUTT_PAPIROSA,papirosa);
// The texture is the brand's data\texture.paa, the picture its data\ui\gear_cig4_x_ca.paa. A cigarette finds its butt
// by its class name (cigs_<brand>_cig4 -> cigs_<brand>_butt), or by cigs_butt = "<class>"; in its config.
// On the ground the litter addon lays one of the shape's four ground objects (cigs_litter_butt_<shape>_<n>), with
// the brand's texture. ItemInfo repeats the textures for a weapon holder (a butt dropped from the inventory).
#define BUTT(MODEL,TYPE) \
    class EGVAR(base,buttBase); \
    class CBA_MiscItem_ItemInfo; \
    class GVAR(butt): EGVAR(base,buttBase) { \
        scope = 1; \
        author = CSTRING(author); \
        displayName = CSTRING(butt); \
        model = MODEL; \
        picture = QPATHTOF(data\ui\gear_cig4_x_ca.paa); \
        hiddenSelectionsTextures[] = { QPATH_TEXTURE, QPATH_TEXTURE }; \
        PVAR(type) = Q(TYPE); \
        class ItemInfo: CBA_MiscItem_ItemInfo { \
            mass = 0.01; \
            hiddenSelections[] = { "Camo", "CamoB" }; \
            hiddenSelectionsTextures[] = { QPATH_TEXTURE, QPATH_TEXTURE }; \
            hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT }; \
        }; \
    }

// The same for a cigar brand: the cigar butt model, data\cigars\cigar_co.paa, the unlit cigar material.
#define BUTT_CIGAR \
    class EGVAR(base,buttBase); \
    class CBA_MiscItem_ItemInfo; \
    class GVAR(butt): EGVAR(base,buttBase) { \
        scope = 1; \
        author = CSTRING(author); \
        displayName = CSTRING(butt); \
        descriptionShort = ECSTRING(base,butt_cigar_desc); \
        model = QPATH_BASE_MODEL_BUTT_CIGAR; \
        picture = QPATHTOF(data\ui\gear_cigar4_x_ca.paa); \
        hiddenSelectionsTextures[] = { QPATH_TEXTURE_CIGAR, QPATH_TEXTURE_CIGAR }; \
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT_CIGAR, QPATH_BASE_RVMAT_CIGAR }; \
        PVAR(type) = "cigar"; \
        class ItemInfo: CBA_MiscItem_ItemInfo { \
            mass = 0.01; \
            hiddenSelections[] = { "Camo", "CamoB" }; \
            hiddenSelectionsTextures[] = { QPATH_TEXTURE_CIGAR, QPATH_TEXTURE_CIGAR }; \
            hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT_CIGAR, QPATH_BASE_RVMAT_CIGAR }; \
        }; \
    }

#define MODLSTRING(key) [LSTRING(DOUBLES(module,key)),LSTRING(TRIPLES(module,key,desc))]

// Unit class preset for an officer (CfgVehicles): a box of cigars on top of the faction's packs.
// PARENT must be the class's real parent, or the inheritance of the unit breaks.
#define OFFICER_CIGARS(CLASS,PARENT) \
    class PARENT; \
    class CLASS: PARENT { \
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) }; \
    }

// The same, for a second officer whose parent was already declared by OFFICER_CIGARS (a class can only be declared once).
#define OFFICER_CIGARS_SAME_PARENT(CLASS,PARENT) \
    class CLASS: PARENT { \
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) }; \
    }

// Explosive specialists and sappers get the same box of cigars: a lit cigar and a fuse.
#define EOD_CIGARS(CLASS,PARENT) OFFICER_CIGARS(CLASS,PARENT)
#define EOD_CIGARS_SAME_PARENT(CLASS,PARENT) OFFICER_CIGARS_SAME_PARENT(CLASS,PARENT)

// Unit class preset for vehicle crews and pilots: a lighter instead of matches (wind, fuel fumes),
// replacing the faction's lighters. Mostly the small ones; now and then the refillable lighter.
// PARENT must be the class's real parent.
#define CREW_LIGHTERS_LIST PVAR(lighters)[] = { { QPVAR(lighter_cricket), 50 }, { QPVAR(lighter_disposable), 40 }, { QPVAR(lighter_zippo), 10 } }

#define CREW_LIGHTER(CLASS,PARENT) \
    class PARENT; \
    class CLASS: PARENT { \
        CREW_LIGHTERS_LIST; \
    }

#define CREW_LIGHTER_SAME_PARENT(CLASS,PARENT) \
    class CLASS: PARENT { \
        CREW_LIGHTERS_LIST; \
    }

// The same for WW2 crews and pilots (Spearhead 1944): no lighters in the ww2 era, so matches with storm matches
// far more often than the ww2 lighter pool gives them (lighterPools.hpp).
#define CREW_MATCHES_WW2_LIST PVAR(lighters)[] = { { QPVAR(matches_standard), 60 }, { QPVAR(matches_storm), 40 } }

#define CREW_MATCHES_WW2(CLASS,PARENT) \
    class PARENT; \
    class CLASS: PARENT { \
        CREW_MATCHES_WW2_LIST; \
    }

#define CREW_MATCHES_WW2_SAME_PARENT(CLASS,PARENT) \
    class CLASS: PARENT { \
        CREW_MATCHES_WW2_LIST; \
    }

// Unit class preset for non-smokers (snipers, divers): no packs and no lighter. PARENT must be the class's real parent.
#define NO_CIGS(CLASS,PARENT) \
    class PARENT; \
    class CLASS: PARENT { \
        PVAR(noCigs) = 1; \
    }

#define NO_CIGS_SAME_PARENT(CLASS,PARENT) \
    class CLASS: PARENT { \
        PVAR(noCigs) = 1; \
    }

// Faction preset line for irregulars (partisans, insurgents, militia, criminals): matches, not lighters.
#define IRREGULAR_MATCHES PVAR(lighters)[] = { QPVAR(matches_standard) }
