// ACE Arsenal Extended (AAE) compat: groups all cigarette brands into one arsenal entry with a brand and a stage selector.
// Plain config data only - without AAE these classes are unused, so no dependency is needed.
// Each brand adds its own items to this model in its aceax.hpp (XtdGearInfos).
// The buttons show only the brand's pack front (data\ui\aceax_logo_ca.paa, made by tools/gear_icons/aceax_logos.py), no label;
// the full name is the tooltip.
// A new brand needs its value here too. AAE hides values without items, so brands from optional addons (savage) are safe to list.

class XtdGearModels {
    class GVAR(cigaretteBase) {
        label = CSTRING(aceax_cigarette);
        author = ECSTRING(main,author);
        options[] = { "brand", "stage" };

        class brand {
            label = CSTRING(aceax_brand);
            centerImage = 1;    // pack front as a square on each button
            values[] = { "alborz", "almyra", "american_spirit", "american_spirit_black", "apollo", "bagango", "baja_blast", "belomorkanal", "black_devil", "bt", "camel", "capstan", "casa_sport", "cleopatra", "craven", "death", "drina", "ducados", "eckstein", "egipskie", "embassy", "ernte_23", "f6", "fdgo_flecktarn", "fdgo_tropentarn", "golden_bat", "gudang_garam", "gudok", "hatamen", "hwarang", "jaffudi", "john_silver", "juno", "klubi", "kosmos", "lambert_butler", "lipa", "lipa_dzwonek", "lucky_strike", "marlboro", "matelot", "morley", "navy_cut", "newport", "nil", "parisienne", "parliament", "pielroja", "popularne", "prima", "prince", "prism", "pryluky", "ruby_queen", "samsun", "savage", "shanhai", "sharig", "sobranie", "sosna", "sparta", "sportsman", "sumer", "troupes", "tyomies", "virginia_slims", "voron", "zamok", "zargabad" };

            class alborz       { label = ""; image = QPATHTOEF(alborz,data\ui\aceax_logo_ca.paa); description = ECSTRING(alborz,cigarette); };
            class almyra       { label = ""; image = QPATHTOEF(almyra,data\ui\aceax_logo_ca.paa); description = ECSTRING(almyra,cigarette); };
            class american_spirit { label = ""; image = QPATHTOEF(american_spirit,data\ui\aceax_logo_ca.paa); description = ECSTRING(american_spirit,cigarette); };
            class american_spirit_black { label = ""; image = QPATHTOEF(american_spirit_black,data\ui\aceax_logo_ca.paa); description = ECSTRING(american_spirit_black,cigarette); };
            class apollo       { label = ""; image = QPATHTOEF(apollo,data\ui\aceax_logo_ca.paa); description = ECSTRING(apollo,cigarette); };
            class bagango      { label = ""; image = QPATHTOEF(bagango,data\ui\aceax_logo_ca.paa); description = ECSTRING(bagango,cigarette); };
            class baja_blast   { label = ""; image = QPATHTOEF(baja_blast,data\ui\aceax_logo_ca.paa); description = ECSTRING(baja_blast,cigarette); };
            class belomorkanal { label = ""; image = QPATHTOEF(belomorkanal,data\ui\aceax_logo_ca.paa); description = ECSTRING(belomorkanal,cigarette); };
            class black_devil  { label = ""; image = QPATHTOEF(black_devil,data\ui\aceax_logo_ca.paa); description = ECSTRING(black_devil,cigarette); };
            class bt           { label = ""; image = QPATHTOEF(bt,data\ui\aceax_logo_ca.paa); description = ECSTRING(bt,cigarette); };
            class camel        { label = ""; image = QPATHTOEF(camel,data\ui\aceax_logo_ca.paa); description = ECSTRING(camel,cigarette); };
            class capstan      { label = ""; image = QPATHTOEF(capstan,data\ui\aceax_logo_ca.paa); description = ECSTRING(capstan,cigarette); };
            class casa_sport   { label = ""; image = QPATHTOEF(casa_sport,data\ui\aceax_logo_ca.paa); description = ECSTRING(casa_sport,cigarette); };
            class cleopatra   { label = ""; image = QPATHTOEF(cleopatra,data\ui\aceax_logo_ca.paa); description = ECSTRING(cleopatra,cigarette); };
            class craven       { label = ""; image = QPATHTOEF(craven,data\ui\aceax_logo_ca.paa); description = ECSTRING(craven,cigarette); };
            class death        { label = ""; image = QPATHTOEF(death,data\ui\aceax_logo_ca.paa); description = ECSTRING(death,cigarette); };
            class drina        { label = ""; image = QPATHTOEF(drina,data\ui\aceax_logo_ca.paa); description = ECSTRING(drina,cigarette); };
            class ducados       { label = ""; image = QPATHTOEF(ducados,data\ui\aceax_logo_ca.paa); description = ECSTRING(ducados,cigarette); };
            class eckstein     { label = ""; image = QPATHTOEF(eckstein,data\ui\aceax_logo_ca.paa); description = ECSTRING(eckstein,cigarette); };
            class embassy      { label = ""; image = QPATHTOEF(embassy,data\ui\aceax_logo_ca.paa); description = ECSTRING(embassy,cigarette); };
            class egipskie     { label = ""; image = QPATHTOEF(egipskie,data\ui\aceax_logo_ca.paa); description = ECSTRING(egipskie,cigarette); };
            class ernte_23     { label = ""; image = QPATHTOEF(ernte_23,data\ui\aceax_logo_ca.paa); description = ECSTRING(ernte_23,cigarette); };
            class f6           { label = ""; image = QPATHTOEF(f6,data\ui\aceax_logo_ca.paa); description = ECSTRING(f6,cigarette); };
            class fdgo_flecktarn { label = ""; image = QPATHTOEF(fdgo_flecktarn,data\ui\aceax_logo_ca.paa); description = ECSTRING(fdgo_flecktarn,cigarette); };
            class fdgo_tropentarn { label = ""; image = QPATHTOEF(fdgo_tropentarn,data\ui\aceax_logo_ca.paa); description = ECSTRING(fdgo_tropentarn,cigarette); };
            class golden_bat   { label = ""; image = QPATHTOEF(golden_bat,data\ui\aceax_logo_ca.paa); description = ECSTRING(golden_bat,cigarette); };
            class gudang_garam { label = ""; image = QPATHTOEF(gudang_garam,data\ui\aceax_logo_ca.paa); description = ECSTRING(gudang_garam,cigarette); };
            class gudok        { label = ""; image = QPATHTOEF(gudok,data\ui\aceax_logo_ca.paa); description = ECSTRING(gudok,cigarette); };
            class hatamen      { label = ""; image = QPATHTOEF(hatamen,data\ui\aceax_logo_ca.paa); description = ECSTRING(hatamen,cigarette); };
            class hwarang      { label = ""; image = QPATHTOEF(hwarang,data\ui\aceax_logo_ca.paa); description = ECSTRING(hwarang,cigarette); };
            class jaffudi      { label = ""; image = QPATHTOEF(jaffudi,data\ui\aceax_logo_ca.paa); description = ECSTRING(jaffudi,cigarette); };
            class john_silver  { label = ""; image = QPATHTOEF(john_silver,data\ui\aceax_logo_ca.paa); description = ECSTRING(john_silver,cigarette); };
            class juno         { label = ""; image = QPATHTOEF(juno,data\ui\aceax_logo_ca.paa); description = ECSTRING(juno,cigarette); };
            class klubi        { label = ""; image = QPATHTOEF(klubi,data\ui\aceax_logo_ca.paa); description = ECSTRING(klubi,cigarette); };
            class kosmos       { label = ""; image = QPATHTOEF(kosmos,data\ui\aceax_logo_ca.paa); description = ECSTRING(kosmos,cigarette); };
            class lambert_butler { label = ""; image = QPATHTOEF(lambert_butler,data\ui\aceax_logo_ca.paa); description = ECSTRING(lambert_butler,cigarette); };
            class lipa         { label = ""; image = QPATHTOEF(lipa,data\ui\aceax_logo_ca.paa); description = ECSTRING(lipa,cigarette); };
            class lipa_dzwonek { label = ""; image = QPATHTOEF(lipa_dzwonek,data\ui\aceax_logo_ca.paa); description = ECSTRING(lipa_dzwonek,cigarette); };
            class lucky_strike { label = ""; image = QPATHTOEF(lucky_strike,data\ui\aceax_logo_ca.paa); description = ECSTRING(lucky_strike,cigarette); };
            class marlboro     { label = ""; image = QPATHTOEF(marlboro,data\ui\aceax_logo_ca.paa); description = ECSTRING(marlboro,cigarette); };
            class matelot      { label = ""; image = QPATHTOEF(matelot,data\ui\aceax_logo_ca.paa); description = ECSTRING(matelot,cigarette); };
            class morley       { label = ""; image = QPATHTOEF(morley,data\ui\aceax_logo_ca.paa); description = ECSTRING(morley,cigarette); };
            class navy_cut     { label = ""; image = QPATHTOEF(navy_cut,data\ui\aceax_logo_ca.paa); description = ECSTRING(navy_cut,cigarette); };
            class newport      { label = ""; image = QPATHTOEF(newport,data\ui\aceax_logo_ca.paa); description = ECSTRING(newport,cigarette); };
            class nil          { label = ""; image = QPATHTOEF(nil,data\ui\aceax_logo_ca.paa); description = ECSTRING(nil,cigarette); };
            class parisienne   { label = ""; image = QPATHTOEF(parisienne,data\ui\aceax_logo_ca.paa); description = ECSTRING(parisienne,cigarette); };
            class parliament   { label = ""; image = QPATHTOEF(parliament,data\ui\aceax_logo_ca.paa); description = ECSTRING(parliament,cigarette); };
            class pielroja     { label = ""; image = QPATHTOEF(pielroja,data\ui\aceax_logo_ca.paa); description = ECSTRING(pielroja,cigarette); };
            class popularne    { label = ""; image = QPATHTOEF(popularne,data\ui\aceax_logo_ca.paa); description = ECSTRING(popularne,cigarette); };
            class prima        { label = ""; image = QPATHTOEF(prima,data\ui\aceax_logo_ca.paa); description = ECSTRING(prima,cigarette); };
            class prince       { label = ""; image = QPATHTOEF(prince,data\ui\aceax_logo_ca.paa); description = ECSTRING(prince,cigarette); };
            class prism        { label = ""; image = QPATHTOEF(prism,data\ui\aceax_logo_ca.paa); description = ECSTRING(prism,cigarette); };
            class pryluky      { label = ""; image = QPATHTOEF(pryluky,data\ui\aceax_logo_ca.paa); description = ECSTRING(pryluky,cigarette); };
            class ruby_queen   { label = ""; image = QPATHTOEF(ruby_queen,data\ui\aceax_logo_ca.paa); description = ECSTRING(ruby_queen,cigarette); };
            class samsun       { label = ""; image = QPATHTOEF(samsun,data\ui\aceax_logo_ca.paa); description = ECSTRING(samsun,cigarette); };
            class savage       { label = "Savage"; description = ECSTRING(savage,cigarette); };    // no logo: its pack is S.O.G.'s, and AAE draws the button even without the CDLC
            class shanhai      { label = ""; image = QPATHTOEF(shanhai,data\ui\aceax_logo_ca.paa); description = ECSTRING(shanhai,cigarette); };
            class sharig       { label = ""; image = QPATHTOEF(sharig,data\ui\aceax_logo_ca.paa); description = ECSTRING(sharig,cigarette); };
            class sobranie     { label = ""; image = QPATHTOEF(sobranie,data\ui\aceax_logo_ca.paa); description = ECSTRING(sobranie,cigarette); };
            class sosna        { label = ""; image = QPATHTOEF(sosna,data\ui\aceax_logo_ca.paa); description = ECSTRING(sosna,cigarette); };
            class sparta       { label = ""; image = QPATHTOEF(sparta,data\ui\aceax_logo_ca.paa); description = ECSTRING(sparta,cigarette); };
            class sportsman    { label = ""; image = QPATHTOEF(sportsman,data\ui\aceax_logo_ca.paa); description = ECSTRING(sportsman,cigarette); };
            class sumer        { label = ""; image = QPATHTOEF(sumer,data\ui\aceax_logo_ca.paa); description = ECSTRING(sumer,cigarette); };
            class troupes      { label = ""; image = QPATHTOEF(troupes,data\ui\aceax_logo_ca.paa); description = ECSTRING(troupes,cigarette); };
            class tyomies      { label = ""; image = QPATHTOEF(tyomies,data\ui\aceax_logo_ca.paa); description = ECSTRING(tyomies,cigarette); };
            class virginia_slims { label = ""; image = QPATHTOEF(virginia_slims,data\ui\aceax_logo_ca.paa); description = ECSTRING(virginia_slims,cigarette); };
            class voron        { label = ""; image = QPATHTOEF(voron,data\ui\aceax_logo_ca.paa); description = ECSTRING(voron,cigarette); };
            class zamok        { label = ""; image = QPATHTOEF(zamok,data\ui\aceax_logo_ca.paa); description = ECSTRING(zamok,cigarette); };
            class zargabad     { label = ""; image = QPATHTOEF(zargabad,data\ui\aceax_logo_ca.paa); description = ECSTRING(zargabad,cigarette); };
        };

        class stage {
            label = CSTRING(aceax_stage);
            values[] = { "s0", "s1", "s2", "s3", "s4" };

            class s0 { label = "0"; };
            class s1 { label = "1"; };
            class s2 { label = "2"; };
            class s3 { label = "3"; };
            class s4 { label = "4"; };
        };
    };

    // facewear
    class CfgGlasses {
        class GVAR(cigarette): GVAR(cigaretteBase) {};
    };

    // nvg slot
    class CfgWeapons {
        class GVAR(cigarette): GVAR(cigaretteBase) {};
    };
};
