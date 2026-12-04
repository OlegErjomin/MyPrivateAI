/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPropertyList_import inherits comDispInterface

facts
    native : iADsPropertyList_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPropertyList_native =
            uncheckedConvert(iADsPropertyList_native, comCreation::createInstance(ComponentClassID, iADsPropertyList_native::iid)),
        new(IADsPropertyList_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPropertyList_native, Interface:queryInterface(iADsPropertyList_native::iid)), comMemory::release).

clauses
    new(IADsPropertyList_native) :-
        new(IADsPropertyList_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPropertyList_import, ::null) :-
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
    propertyCount() = PlCount :-
        VipHR000 = native:propertyCount_get(PlCount),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []).

clauses
    next() = PrologPVariant :-
        ComPVariant = variant::allocateComVariant(),
        VipHR000 = native:next(ComPVariant),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []),
        PrologPVariant = variant::toVariantAndClear(ComPVariant, comMemory::release).

clauses
    skip(CElements) :-
        VipHR000 = native:skip(CElements),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, [core::namedValue("CElements", core::integer(CElements))]).

clauses
    reset() :-
        VipHR000 = native:reset(),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []).

clauses
    item(PrologVarIndex) = PrologPVariant :-
        ComVarIndex = variant::toCOMVariant(PrologVarIndex),
        ComPVariant = variant::allocateComVariant(),
        VipHR000 = native:item(ComVarIndex, ComPVariant),
        variant::clear(ComVarIndex, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []),
        PrologPVariant = variant::toVariantAndClear(ComPVariant, comMemory::release).

clauses
    getPropertyItem(PrologBstrName, LnADsType) = PrologPVariant :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComPVariant = variant::allocateComVariant(),
        VipHR000 = native:getPropertyItem(ComBstrName, LnADsType, ComPVariant),
        basicString::release(ComBstrName),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native,
            [core::namedValue("BstrName", core::string(PrologBstrName)), core::namedValue("LnADsType", core::integer(LnADsType))]),
        PrologPVariant = variant::toVariantAndClear(ComPVariant, comMemory::release).

clauses
    putPropertyItem(PrologVarData) :-
        ComVarData = variant::toCOMVariant(PrologVarData),
        VipHR000 = native:putPropertyItem(ComVarData),
        variant::clear(ComVarData, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []).

clauses
    resetPropertyItem(PrologVarEntry) :-
        ComVarEntry = variant::toCOMVariant(PrologVarEntry),
        VipHR000 = native:resetPropertyItem(ComVarEntry),
        variant::clear(ComVarEntry, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []).

clauses
    purgePropertyList() :-
        VipHR000 = native:purgePropertyList(),
        comExceptionCheck::check2(VipHR000, iADsPropertyList_native::iid, native, []).

clauses
    iADsPropertyList_native() = uncheckedConvert(iADsPropertyList_native, getIUnknown()).

end implement iADsPropertyList_import
