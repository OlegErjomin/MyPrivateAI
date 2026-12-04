/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsResource_import inherits iADs_import

facts
    native : iADsResource_native.

clauses
    newComponent(ComponentClassID) :-
        IADsResource_native = uncheckedConvert(iADsResource_native, comCreation::createInstance(ComponentClassID, iADsResource_native::iid)),
        new(IADsResource_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsResource_native, Interface:queryInterface(iADsResource_native::iid)), comMemory::release).

clauses
    new(IADsResource_native) :-
        new(IADsResource_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsResource_import, ::null) :-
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
    user() = PrologRetval :-
        VipHR000 = native:user_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsResource_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    userPath() = PrologRetval :-
        VipHR000 = native:userPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsResource_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    path() = PrologRetval :-
        VipHR000 = native:path_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsResource_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    lockCount() = Retval :-
        VipHR000 = native:lockCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsResource_native::iid, native, []).

clauses
    iADsResource_native() = uncheckedConvert(iADsResource_native, getIUnknown()).

end implement iADsResource_import
