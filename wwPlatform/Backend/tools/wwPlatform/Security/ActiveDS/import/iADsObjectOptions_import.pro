/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsObjectOptions_import inherits comDispInterface

facts
    native : iADsObjectOptions_native.

clauses
    newComponent(ComponentClassID) :-
        IADsObjectOptions_native =
            uncheckedConvert(iADsObjectOptions_native, comCreation::createInstance(ComponentClassID, iADsObjectOptions_native::iid)),
        new(IADsObjectOptions_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsObjectOptions_native, Interface:queryInterface(iADsObjectOptions_native::iid)), comMemory::release).

clauses
    new(IADsObjectOptions_native) :-
        new(IADsObjectOptions_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsObjectOptions_import, ::null) :-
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
    getOption(LnOption) = PrologPvValue :-
        ComPvValue = variant::allocateComVariant(),
        VipHR000 = native:getOption(LnOption, ComPvValue),
        comExceptionCheck::check2(VipHR000, iADsObjectOptions_native::iid, native, [core::namedValue("LnOption", core::integer(LnOption))]),
        PrologPvValue = variant::toVariantAndClear(ComPvValue, comMemory::release).

clauses
    setOption(LnOption, PrologVValue) :-
        ComVValue = variant::toCOMVariant(PrologVValue),
        VipHR000 = native:setOption(LnOption, ComVValue),
        variant::clear(ComVValue, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsObjectOptions_native::iid, native, [core::namedValue("LnOption", core::integer(LnOption))]).

clauses
    iADsObjectOptions_native() = uncheckedConvert(iADsObjectOptions_native, getIUnknown()).

end implement iADsObjectOptions_import
