/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsExtension_import inherits comInterface

facts
    native : iADsExtension_native.

clauses
    newComponent(ComponentClassID) :-
        IADsExtension_native = uncheckedConvert(iADsExtension_native, comCreation::createInstance(ComponentClassID, iADsExtension_native::iid)),
        new(IADsExtension_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsExtension_native, Interface:queryInterface(iADsExtension_native::iid)), comMemory::release).

clauses
    new(IADsExtension_native) :-
        new(IADsExtension_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsExtension_import, ::null) :-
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
    operate(DwCode, PrologVarData1, PrologVarData2, PrologVarData3) :-
        ComVarData1 = variant::toCOMVariant(PrologVarData1),
        ComVarData2 = variant::toCOMVariant(PrologVarData2),
        ComVarData3 = variant::toCOMVariant(PrologVarData3),
        VipHR000 = native:operate(DwCode, ComVarData1, ComVarData2, ComVarData3),
        variant::clear(ComVarData1, comMemory::release),
        variant::clear(ComVarData2, comMemory::release),
        variant::clear(ComVarData3, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsExtension_native::iid, native, [core::namedValue("DwCode", core::unsigned(DwCode))]).

clauses
    privateGetIDsOfNames(Riid, RgszNames, CNames, Lcid, Rgdispid) :-
        VipHR000 = native:privateGetIDsOfNames(Riid, RgszNames, CNames, Lcid, Rgdispid),
        comExceptionCheck::check2(VipHR000, iADsExtension_native::iid, native,
            [core::namedValue("CNames", core::unsigned(CNames)), core::namedValue("Lcid", core::unsigned(Lcid))]).

clauses
    privateInvoke(DispidMember, Riid, Lcid, WFlags, Pdispparams, PrologPvarResult, PuArgErr) :-
        ComPvarResult = variant::allocateComVariant(),
        VipHR000 = native:privateInvoke(DispidMember, Riid, Lcid, WFlags, Pdispparams, ComPvarResult, PuArgErr),
        comExceptionCheck::check2(VipHR000, iADsExtension_native::iid, native,
            [
                core::namedValue("DispidMember", core::integer(DispidMember)),
                core::namedValue("Lcid", core::unsigned(Lcid)),
                core::namedValue("WFlags", core::unsigned(WFlags)),
                core::namedValue("Pdispparams", core::pointer(uncheckedConvert(pointer, Pdispparams)))
            ]),
        PrologPvarResult = variant::toVariantAndClear(ComPvarResult, comMemory::release).

clauses
    iADsExtension_native() = uncheckedConvert(iADsExtension_native, getIUnknown()).

end implement iADsExtension_import
