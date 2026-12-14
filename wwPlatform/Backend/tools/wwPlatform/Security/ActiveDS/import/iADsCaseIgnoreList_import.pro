/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsCaseIgnoreList_import inherits comDispInterface

facts
    native : iADsCaseIgnoreList_native.

clauses
    newComponent(ComponentClassID) :-
        IADsCaseIgnoreList_native =
            uncheckedConvert(iADsCaseIgnoreList_native, comCreation::createInstance(ComponentClassID, iADsCaseIgnoreList_native::iid)),
        new(IADsCaseIgnoreList_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsCaseIgnoreList_native, Interface:queryInterface(iADsCaseIgnoreList_native::iid)), comMemory::release).

clauses
    new(IADsCaseIgnoreList_native) :-
        new(IADsCaseIgnoreList_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsCaseIgnoreList_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comDispInterface::new(Native, Release).

clauses
    caseIgnoreList() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:caseIgnoreList_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsCaseIgnoreList_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    caseIgnoreList(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:caseIgnoreList_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsCaseIgnoreList_native::iid, native, []).

clauses
    iADsCaseIgnoreList_native() = uncheckedConvert(iADsCaseIgnoreList_native, getIUnknown()).

end implement iADsCaseIgnoreList_import
