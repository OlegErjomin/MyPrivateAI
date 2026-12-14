/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsNetAddress_import inherits comDispInterface

facts
    native : iADsNetAddress_native.

clauses
    newComponent(ComponentClassID) :-
        IADsNetAddress_native = uncheckedConvert(iADsNetAddress_native, comCreation::createInstance(ComponentClassID, iADsNetAddress_native::iid)),
        new(IADsNetAddress_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsNetAddress_native, Interface:queryInterface(iADsNetAddress_native::iid)), comMemory::release).

clauses
    new(IADsNetAddress_native) :-
        new(IADsNetAddress_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsNetAddress_import, ::null) :-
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
    addressType() = Retval :-
        VipHR000 = native:addressType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsNetAddress_native::iid, native, []).

clauses
    addressType(Retval) :-
        VipHR000 = native:addressType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsNetAddress_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    address() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:address_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsNetAddress_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    address(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:address_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsNetAddress_native::iid, native, []).

clauses
    iADsNetAddress_native() = uncheckedConvert(iADsNetAddress_native, getIUnknown()).

end implement iADsNetAddress_import
