/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPathname_import inherits comDispInterface

facts
    native : iADsPathname_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPathname_native = uncheckedConvert(iADsPathname_native, comCreation::createInstance(ComponentClassID, iADsPathname_native::iid)),
        new(IADsPathname_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPathname_native, Interface:queryInterface(iADsPathname_native::iid)), comMemory::release).

clauses
    new(IADsPathname_native) :-
        new(IADsPathname_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPathname_import, ::null) :-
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
    set(PrologBstrADsPath, LnSetType) :-
        ComBstrADsPath = basicString::toBstr(PrologBstrADsPath),
        VipHR000 = native:set(ComBstrADsPath, LnSetType),
        basicString::release(ComBstrADsPath),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native,
            [core::namedValue("BstrADsPath", core::string(PrologBstrADsPath)), core::namedValue("LnSetType", core::integer(LnSetType))]).

clauses
    setDisplayType(LnDisplayType) :-
        VipHR000 = native:setDisplayType(LnDisplayType),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, [core::namedValue("LnDisplayType", core::integer(LnDisplayType))]).

clauses
    retrieve(LnFormatType) = PrologPbstrADsPath :-
        VipHR000 = native:retrieve(LnFormatType, ComPbstrADsPath),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, [core::namedValue("LnFormatType", core::integer(LnFormatType))]),
        PrologPbstrADsPath = basicString::toString(ComPbstrADsPath),
        basicString::release(ComPbstrADsPath).

clauses
    getNumElements() = PlnNumPathElements :-
        VipHR000 = native:getNumElements(PlnNumPathElements),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, []).

clauses
    getElement(LnElementIndex) = PrologPbstrElement :-
        VipHR000 = native:getElement(LnElementIndex, ComPbstrElement),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, [core::namedValue("LnElementIndex", core::integer(LnElementIndex))]),
        PrologPbstrElement = basicString::toString(ComPbstrElement),
        basicString::release(ComPbstrElement).

clauses
    addLeafElement(PrologBstrLeafElement) :-
        ComBstrLeafElement = basicString::toBstr(PrologBstrLeafElement),
        VipHR000 = native:addLeafElement(ComBstrLeafElement),
        basicString::release(ComBstrLeafElement),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native,
            [core::namedValue("BstrLeafElement", core::string(PrologBstrLeafElement))]).

clauses
    removeLeafElement() :-
        VipHR000 = native:removeLeafElement(),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, []).

clauses
    copyPath() = PpAdsPath :-
        VipHR000 = native:copyPath(PpAdsPath),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, []).

clauses
    getEscapedElement(LnReserved, PrologBstrInStr) = PrologPbstrOutStr :-
        ComBstrInStr = basicString::toBstr(PrologBstrInStr),
        VipHR000 = native:getEscapedElement(LnReserved, ComBstrInStr, ComPbstrOutStr),
        basicString::release(ComBstrInStr),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native,
            [core::namedValue("LnReserved", core::integer(LnReserved)), core::namedValue("BstrInStr", core::string(PrologBstrInStr))]),
        PrologPbstrOutStr = basicString::toString(ComPbstrOutStr),
        basicString::release(ComPbstrOutStr).

clauses
    escapedMode() = Retval :-
        VipHR000 = native:escapedMode_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, []).

clauses
    escapedMode(Retval) :-
        VipHR000 = native:escapedMode_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPathname_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsPathname_native() = uncheckedConvert(iADsPathname_native, getIUnknown()).

end implement iADsPathname_import
