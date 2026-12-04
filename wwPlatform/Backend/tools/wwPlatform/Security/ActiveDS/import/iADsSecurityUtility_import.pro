/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsSecurityUtility_import inherits comDispInterface

facts
    native : iADsSecurityUtility_native.

clauses
    newComponent(ComponentClassID) :-
        IADsSecurityUtility_native =
            uncheckedConvert(iADsSecurityUtility_native, comCreation::createInstance(ComponentClassID, iADsSecurityUtility_native::iid)),
        new(IADsSecurityUtility_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsSecurityUtility_native, Interface:queryInterface(iADsSecurityUtility_native::iid)), comMemory::release).

clauses
    new(IADsSecurityUtility_native) :-
        new(IADsSecurityUtility_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsSecurityUtility_import, ::null) :-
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
    getSecurityDescriptor(PrologVarPath, LPathFormat, LFormat) = PrologPVariant :-
        ComVarPath = variant::toCOMVariant(PrologVarPath),
        ComPVariant = variant::allocateComVariant(),
        VipHR000 = native:getSecurityDescriptor(ComVarPath, LPathFormat, LFormat, ComPVariant),
        variant::clear(ComVarPath, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsSecurityUtility_native::iid, native,
            [core::namedValue("LPathFormat", core::integer(LPathFormat)), core::namedValue("LFormat", core::integer(LFormat))]),
        PrologPVariant = variant::toVariantAndClear(ComPVariant, comMemory::release).

clauses
    setSecurityDescriptor(PrologVarPath, LPathFormat, PrologVarData, LDataFormat) :-
        ComVarPath = variant::toCOMVariant(PrologVarPath),
        ComVarData = variant::toCOMVariant(PrologVarData),
        VipHR000 = native:setSecurityDescriptor(ComVarPath, LPathFormat, ComVarData, LDataFormat),
        variant::clear(ComVarPath, comMemory::release),
        variant::clear(ComVarData, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsSecurityUtility_native::iid, native,
            [core::namedValue("LPathFormat", core::integer(LPathFormat)), core::namedValue("LDataFormat", core::integer(LDataFormat))]).

clauses
    convertSecurityDescriptor(PrologVarSD, LDataFormat, LOutFormat) = PrologPResult :-
        ComVarSD = variant::toCOMVariant(PrologVarSD),
        ComPResult = variant::allocateComVariant(),
        VipHR000 = native:convertSecurityDescriptor(ComVarSD, LDataFormat, LOutFormat, ComPResult),
        variant::clear(ComVarSD, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsSecurityUtility_native::iid, native,
            [core::namedValue("LDataFormat", core::integer(LDataFormat)), core::namedValue("LOutFormat", core::integer(LOutFormat))]),
        PrologPResult = variant::toVariantAndClear(ComPResult, comMemory::release).

clauses
    securityMask() = Retval :-
        VipHR000 = native:securityMask_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityUtility_native::iid, native, []).

clauses
    securityMask(Retval) :-
        VipHR000 = native:securityMask_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityUtility_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsSecurityUtility_native() = uncheckedConvert(iADsSecurityUtility_native, getIUnknown()).

end implement iADsSecurityUtility_import
