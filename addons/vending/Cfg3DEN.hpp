// Eden Editor event handlers (#464): a newly placed machine gets a random look once (cigs_vending_fnc_edenEvent).
// Loading, pasting, undo and redo bring machines back with their look: they block the roll for a moment.
#define EDEN_EVENT(EVENT) QUOTE(if (!isNil QQFUNC(edenEvent)) then { [ARR_2(EVENT,_this)] call FUNC(edenEvent) })

class Cfg3DEN {
    class EventHandlers {
        class ADDON {
            OnEditableEntityAdded = EDEN_EVENT('added');
            OnMissionLoad = EDEN_EVENT('block');
            OnMissionNew = EDEN_EVENT('block');
            OnPaste = EDEN_EVENT('block');
            OnPasteUnitOrig = EDEN_EVENT('block');
            OnUndo = EDEN_EVENT('block');
            OnRedo = EDEN_EVENT('block');
            OnMissionPreviewEnd = EDEN_EVENT('block');
            OnTerrainNew = EDEN_EVENT('block');
        };
    };
};
