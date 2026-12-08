// the CVO spray cans: ACE's cans with a lighter mass and the raven's caw among the spray sounds
#define SPRAYCAN(COLOUR) class CVO_Spraypaint##COLOUR: ACE_Spraypaint##COLOUR {\
    author = "Zorn";\
    displayName = CSTRING(spraycan);\
    descriptionShort = CSTRING(spraycan_desc);\
    scope = 1;\
    class ItemInfo: CBA_MiscItem_ItemInfo {\
        mass = 1;\
    };\
    sounds[] = {"cvo_raven_caw", "ace_tagging_spray", "ace_tagging_spray01", "ace_tagging_spray02"};\
}

class CfgWeapons {

    class CBA_MiscItem_ItemInfo;

    class ACE_SpraypaintBlack;
    class ACE_SpraypaintWhite;
    class ACE_SpraypaintRed;

    SPRAYCAN(Black);
    SPRAYCAN(White);
    SPRAYCAN(Red);
};
