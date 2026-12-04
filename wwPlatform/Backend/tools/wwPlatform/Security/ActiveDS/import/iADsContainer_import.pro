/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsContainer_import inherits comDispInterface

facts
    native : iADsContainer_native.

clauses
    newComponent(ComponentClassID) :-
        IADsContainer_native = uncheckedConvert(iADsContainer_native, comCreation::createInstance(ComponentClassID, iADsContainer_native::iid)),
        new(IADsContainer_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsContainer_native, Interface:queryInterface(iADsContainer_native::iid)), comMemory::release).

clauses
    new(IADsContainer_native) :-
        new(IADsContainer_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsContainer_import, ::null) :-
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
    count() = Retval :-
        VipHR000 = native:count_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []).

clauses
    predicatenewEnum() = Retval :-
        VipHR000 = native:predicatenewEnum_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []).

clauses
    filter() = PrologPVar :-
        ComPVar = variant::allocateComVariant(),
        VipHR000 = native:filter_get(ComPVar),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []),
        PrologPVar = variant::toVariantAndClear(ComPVar, comMemory::release).

clauses
    filter(PrologPVar) :-
        ComPVar = variant::toCOMVariant(PrologPVar),
        VipHR000 = native:filter_put(ComPVar),
        variant::clear(ComPVar, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []).

clauses
    hints() = PrologPvFilter :-
        ComPvFilter = variant::allocateComVariant(),
        VipHR000 = native:hints_get(ComPvFilter),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []),
        PrologPvFilter = variant::toVariantAndClear(ComPvFilter, comMemory::release).

clauses
    hints(PrologPvFilter) :-
        ComPvFilter = variant::toCOMVariant(PrologPvFilter),
        VipHR000 = native:hints_put(ComPvFilter),
        variant::clear(ComPvFilter, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native, []).

clauses
    getObject(PrologClassName, PrologRelativeName) = PpObject :-
        ComClassName = basicString::toBstr(PrologClassName),
        ComRelativeName = basicString::toBstr(PrologRelativeName),
        VipHR000 = native:getObject(ComClassName, ComRelativeName, PpObject),
        basicString::release(ComClassName),
        basicString::release(ComRelativeName),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native,
            [core::namedValue("ClassName", core::string(PrologClassName)), core::namedValue("RelativeName", core::string(PrologRelativeName))]).

clauses
    create(PrologClassName, PrologRelativeName) = PpObject :-
        ComClassName = basicString::toBstr(PrologClassName),
        ComRelativeName = basicString::toBstr(PrologRelativeName),
        VipHR000 = native:create(ComClassName, ComRelativeName, PpObject),
        basicString::release(ComClassName),
        basicString::release(ComRelativeName),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native,
            [core::namedValue("ClassName", core::string(PrologClassName)), core::namedValue("RelativeName", core::string(PrologRelativeName))]).

clauses
    delete(PrologBstrClassName, PrologBstrRelativeName) :-
        ComBstrClassName = basicString::toBstr(PrologBstrClassName),
        ComBstrRelativeName = basicString::toBstr(PrologBstrRelativeName),
        VipHR000 = native:delete(ComBstrClassName, ComBstrRelativeName),
        basicString::release(ComBstrClassName),
        basicString::release(ComBstrRelativeName),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native,
            [
                core::namedValue("BstrClassName", core::string(PrologBstrClassName)),
                core::namedValue("BstrRelativeName", core::string(PrologBstrRelativeName))
            ]).

clauses
    copyHere(PrologSourceName, PrologNewName) = PpObject :-
        ComSourceName = basicString::toBstr(PrologSourceName),
        ComNewName = basicString::toBstr(PrologNewName),
        VipHR000 = native:copyHere(ComSourceName, ComNewName, PpObject),
        basicString::release(ComSourceName),
        basicString::release(ComNewName),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native,
            [core::namedValue("SourceName", core::string(PrologSourceName)), core::namedValue("NewName", core::string(PrologNewName))]).

clauses
    moveHere(PrologSourceName, PrologNewName) = PpObject :-
        ComSourceName = basicString::toBstr(PrologSourceName),
        ComNewName = basicString::toBstr(PrologNewName),
        VipHR000 = native:moveHere(ComSourceName, ComNewName, PpObject),
        basicString::release(ComSourceName),
        basicString::release(ComNewName),
        comExceptionCheck::check2(VipHR000, iADsContainer_native::iid, native,
            [core::namedValue("SourceName", core::string(PrologSourceName)), core::namedValue("NewName", core::string(PrologNewName))]).

clauses
    iADsContainer_native() = uncheckedConvert(iADsContainer_native, getIUnknown()).

end implement iADsContainer_import
