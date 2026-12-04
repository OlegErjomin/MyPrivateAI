/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iPrivateDispatch_import inherits comInterface

facts
    native : iPrivateDispatch_native.

clauses
    newComponent(ComponentClassID) :-
        IPrivateDispatch_native =
            uncheckedConvert(iPrivateDispatch_native, comCreation::createInstance(ComponentClassID, iPrivateDispatch_native::iid)),
        new(IPrivateDispatch_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iPrivateDispatch_native, Interface:queryInterface(iPrivateDispatch_native::iid)), comMemory::release).

clauses
    new(IPrivateDispatch_native) :-
        new(IPrivateDispatch_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iPrivateDispatch_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comInterface::new(Native, Release).

clauses
    aDSIInitializeDispatchManager(DwExtensionId) :-
        VipHR000 = native:aDSIInitializeDispatchManager(DwExtensionId),
        comExceptionCheck::check2(VipHR000, iPrivateDispatch_native::iid, native, [core::namedValue("DwExtensionId", core::integer(DwExtensionId))]).

clauses
    aDSIGetTypeInfoCount(Pctinfo) :-
        VipHR000 = native:aDSIGetTypeInfoCount(Pctinfo),
        comExceptionCheck::check2(VipHR000, iPrivateDispatch_native::iid, native, []).

clauses
    aDSIGetTypeInfo(Itinfo, Lcid, PrologPpTInfo) :-
        VipHR000 = native:aDSIGetTypeInfo(Itinfo, Lcid, _ComPpTInfo),
        comExceptionCheck::check2(VipHR000, iPrivateDispatch_native::iid, native,
            [core::namedValue("Itinfo", core::unsigned(Itinfo)), core::namedValue("Lcid", core::unsigned(Lcid))]),
        PrologPpTInfo = iTypeInfo_native::null.
        %::newOrNull(ComPpTInfo, comMemory::release).

clauses
    aDSIGetIDsOfNames(Riid, RgszNames, CNames, Lcid, Rgdispid) :-
        VipHR000 = native:aDSIGetIDsOfNames(Riid, RgszNames, CNames, Lcid, Rgdispid),
        comExceptionCheck::check2(VipHR000, iPrivateDispatch_native::iid, native,
            [core::namedValue("CNames", core::unsigned(CNames)), core::namedValue("Lcid", core::unsigned(Lcid))]).

clauses
    aDSIInvoke(DispidMember, Riid, Lcid, WFlags, Pdispparams, PrologPvarResult, PuArgErr) :-
        ComPvarResult = variant::allocateComVariant(),
        VipHR000 = native:aDSIInvoke(DispidMember, Riid, Lcid, WFlags, Pdispparams, ComPvarResult, PuArgErr),
        comExceptionCheck::check2(VipHR000, iPrivateDispatch_native::iid, native,
            [
                core::namedValue("DispidMember", core::integer(DispidMember)),
                core::namedValue("Lcid", core::unsigned(Lcid)),
                core::namedValue("WFlags", core::unsigned(WFlags)),
                core::namedValue("Pdispparams", core::pointer(uncheckedConvert(pointer, Pdispparams)))
            ]),
        PrologPvarResult = variant::toVariantAndClear(ComPvarResult, comMemory::release).

clauses
    iPrivateDispatch_native() = uncheckedConvert(iPrivateDispatch_native, getIUnknown()).

end implement iPrivateDispatch_import
