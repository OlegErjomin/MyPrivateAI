/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iPrivateUnknown_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iPrivateUnknown_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iPrivateUnknown_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iPrivateUnknown_native::iid, TraceId).

clauses
    aDSIInitializeObject(ComLpszUserName, ComLpszPassword, ComLnReserved) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologLpszUserName = basicString::toString(ComLpszUserName),
            PrologLpszPassword = basicString::toString(ComLpszPassword),
            implementation_fact:iPrivateUnknown_aDSIInitializeObject(PrologLpszUserName, PrologLpszPassword, ComLnReserved),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    aDSIReleaseObject() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iPrivateUnknown_aDSIReleaseObject(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iPrivateUnknown_export
