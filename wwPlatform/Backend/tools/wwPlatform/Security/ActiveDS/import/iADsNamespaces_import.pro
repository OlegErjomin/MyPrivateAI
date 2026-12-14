/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsNamespaces_import inherits iADs_import

facts
    native : iADsNamespaces_native.

clauses
    newComponent(ComponentClassID) :-
        IADsNamespaces_native = uncheckedConvert(iADsNamespaces_native, comCreation::createInstance(ComponentClassID, iADsNamespaces_native::iid)),
        new(IADsNamespaces_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsNamespaces_native, Interface:queryInterface(iADsNamespaces_native::iid)), comMemory::release).

clauses
    new(IADsNamespaces_native) :-
        new(IADsNamespaces_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsNamespaces_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        iADs_import::new(Native, Release).

clauses
    defaultContainer() = PrologRetval :-
        VipHR000 = native:defaultContainer_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsNamespaces_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    defaultContainer(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:defaultContainer_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsNamespaces_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsNamespaces_native() = uncheckedConvert(iADsNamespaces_native, getIUnknown()).

end implement iADsNamespaces_import
