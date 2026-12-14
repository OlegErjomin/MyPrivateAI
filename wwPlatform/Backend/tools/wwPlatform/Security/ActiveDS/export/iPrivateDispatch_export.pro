/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iPrivateDispatch_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iPrivateDispatch_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iPrivateDispatch_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iPrivateDispatch_native::iid, TraceId).

clauses
    aDSIInitializeDispatchManager(ComDwExtensionId) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iPrivateDispatch_aDSIInitializeDispatchManager(ComDwExtensionId),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    aDSIGetTypeInfoCount(Pctinfo) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iPrivateDispatch_aDSIGetTypeInfoCount(Pctinfo),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Pctinfo = 0
        end try.

clauses
    aDSIGetTypeInfo(ComItinfo, ComLcid, PpTInfo) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iPrivateDispatch_aDSIGetTypeInfo(ComItinfo, ComLcid, PpTInfo),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpTInfo = iTypeInfo_native::null
        end try.

clauses
    aDSIGetIDsOfNames(ComRiid, ComRgszNames, ComCNames, ComLcid, Rgdispid) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iPrivateDispatch_aDSIGetIDsOfNames(PrologRiid, ComRgszNames, ComCNames, ComLcid, Rgdispid),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Rgdispid = 0
        end try.

clauses
    aDSIInvoke(ComDispidMember, ComRiid, ComLcid, ComWFlags, ComPdispparams, ComPvarResult, PuArgErr) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iPrivateDispatch_aDSIInvoke(ComDispidMember, PrologRiid, ComLcid, ComWFlags, ComPdispparams,
                PrologPvarResult, PuArgErr),
            variant::fillCOMVariant(PrologPvarResult, ComPvarResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PuArgErr = 0
        end try.

end implement iPrivateDispatch_export
