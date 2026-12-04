/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsCollection_import inherits comDispInterface

facts
    native : iADsCollection_native.

clauses
    newComponent(ComponentClassID) :-
        IADsCollection_native = uncheckedConvert(iADsCollection_native, comCreation::createInstance(ComponentClassID, iADsCollection_native::iid)),
        new(IADsCollection_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsCollection_native, Interface:queryInterface(iADsCollection_native::iid)), comMemory::release).

clauses
    new(IADsCollection_native) :-
        new(IADsCollection_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsCollection_import, ::null) :-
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
    predicatenewEnum() = PpEnumerator :-
        VipHR000 = native:predicatenewEnum_get(PpEnumerator),
        comExceptionCheck::check2(VipHR000, iADsCollection_native::iid, native, []).

clauses
    add(PrologBstrName, PrologVItem) :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComVItem = variant::toCOMVariant(PrologVItem),
        VipHR000 = native:add(ComBstrName, ComVItem),
        basicString::release(ComBstrName),
        variant::clear(ComVItem, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsCollection_native::iid, native, [core::namedValue("BstrName", core::string(PrologBstrName))]).

clauses
    remove(PrologBstrItemToBeRemoved) :-
        ComBstrItemToBeRemoved = basicString::toBstr(PrologBstrItemToBeRemoved),
        VipHR000 = native:remove(ComBstrItemToBeRemoved),
        basicString::release(ComBstrItemToBeRemoved),
        comExceptionCheck::check2(VipHR000, iADsCollection_native::iid, native,
            [core::namedValue("BstrItemToBeRemoved", core::string(PrologBstrItemToBeRemoved))]).

clauses
    getObject(PrologBstrName) = PrologPvItem :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComPvItem = variant::allocateComVariant(),
        VipHR000 = native:getObject(ComBstrName, ComPvItem),
        basicString::release(ComBstrName),
        comExceptionCheck::check2(VipHR000, iADsCollection_native::iid, native, [core::namedValue("BstrName", core::string(PrologBstrName))]),
        PrologPvItem = variant::toVariantAndClear(ComPvItem, comMemory::release).

clauses
    iADsCollection_native() = uncheckedConvert(iADsCollection_native, getIUnknown()).

end implement iADsCollection_import
