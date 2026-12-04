/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPropertyValue2_import inherits comDispInterface

facts
    native : iADsPropertyValue2_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPropertyValue2_native =
            uncheckedConvert(iADsPropertyValue2_native, comCreation::createInstance(ComponentClassID, iADsPropertyValue2_native::iid)),
        new(IADsPropertyValue2_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPropertyValue2_native, Interface:queryInterface(iADsPropertyValue2_native::iid)), comMemory::release).

clauses
    new(IADsPropertyValue2_native) :-
        new(IADsPropertyValue2_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPropertyValue2_import, ::null) :-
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
    getObjectProperty(LnADsType) = PrologPvProp :-
        ComPvProp = variant::allocateComVariant(),
        VipHR000 = native:getObjectProperty(LnADsType, ComPvProp),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue2_native::iid, native, []),
        PrologPvProp = variant::toVariantAndClear(ComPvProp, comMemory::release).

clauses
    putObjectProperty(LnADsType, PrologVProp) :-
        ComVProp = variant::toCOMVariant(PrologVProp),
        VipHR000 = native:putObjectProperty(LnADsType, ComVProp),
        variant::clear(ComVProp, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue2_native::iid, native, [core::namedValue("LnADsType", core::integer(LnADsType))]).

clauses
    iADsPropertyValue2_native() = uncheckedConvert(iADsPropertyValue2_native, getIUnknown()).

end implement iADsPropertyValue2_import
