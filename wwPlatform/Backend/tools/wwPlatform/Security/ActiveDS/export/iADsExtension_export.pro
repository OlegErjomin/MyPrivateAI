/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsExtension_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iADsExtension_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsExtension_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsExtension_native::iid,
            TraceId).

clauses
    operate(ComDwCode, ComVarData1, ComVarData2, ComVarData3) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarData1 = variant::toVariantAndClear(ComVarData1, comMemory::keep),
            PrologVarData2 = variant::toVariantAndClear(ComVarData2, comMemory::keep),
            PrologVarData3 = variant::toVariantAndClear(ComVarData3, comMemory::keep),
            implementation_fact:iADsExtension_operate(ComDwCode, PrologVarData1, PrologVarData2, PrologVarData3),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    privateGetIDsOfNames(ComRiid, ComRgszNames, ComCNames, ComLcid, Rgdispid) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iADsExtension_privateGetIDsOfNames(PrologRiid, ComRgszNames, ComCNames, ComLcid, Rgdispid),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Rgdispid = 0
        end try.

clauses
    privateInvoke(ComDispidMember, ComRiid, ComLcid, ComWFlags, ComPdispparams, ComPvarResult, PuArgErr) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iADsExtension_privateInvoke(ComDispidMember, PrologRiid, ComLcid, ComWFlags, ComPdispparams,
                PrologPvarResult, PuArgErr),
            variant::fillCOMVariant(PrologPvarResult, ComPvarResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PuArgErr = 0
        end try.

end implement iADsExtension_export
