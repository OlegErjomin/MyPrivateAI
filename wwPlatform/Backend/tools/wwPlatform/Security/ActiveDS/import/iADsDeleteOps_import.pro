/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsDeleteOps_import inherits comDispInterface

facts
    native : iADsDeleteOps_native.

clauses
    newComponent(ComponentClassID) :-
        IADsDeleteOps_native = uncheckedConvert(iADsDeleteOps_native, comCreation::createInstance(ComponentClassID, iADsDeleteOps_native::iid)),
        new(IADsDeleteOps_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsDeleteOps_native, Interface:queryInterface(iADsDeleteOps_native::iid)), comMemory::release).

clauses
    new(IADsDeleteOps_native) :-
        new(IADsDeleteOps_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsDeleteOps_import, ::null) :-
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
    deleteObject(LnFlags) :-
        VipHR000 = native:deleteObject(LnFlags),
        comExceptionCheck::check2(VipHR000, iADsDeleteOps_native::iid, native, [core::namedValue("LnFlags", core::integer(LnFlags))]).

clauses
    iADsDeleteOps_native() = uncheckedConvert(iADsDeleteOps_native, getIUnknown()).

end implement iADsDeleteOps_import
