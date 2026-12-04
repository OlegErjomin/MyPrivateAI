/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iDirectorySearch_import inherits comInterface
    open activeds_types

facts
    native : iDirectorySearch_native.

clauses
    newComponent(ComponentClassID) :-
        IDirectorySearch_native =
            uncheckedConvert(iDirectorySearch_native, comCreation::createInstance(ComponentClassID, iDirectorySearch_native::iid)),
        new(IDirectorySearch_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iDirectorySearch_native, Interface:queryInterface(iDirectorySearch_native::iid)), comMemory::release).

clauses
    new(IDirectorySearch_native) :-
        new(IDirectorySearch_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iDirectorySearch_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comInterface::new(Native, Release).

clauses
    setSearchPreference(PrologPSearchPrefs, DwNumPrefs) :-
        ComPSearchPrefs = prologToCom_ads_searchpref_info(PrologPSearchPrefs),
        VipHR000 = native:setSearchPreference(ComPSearchPrefs, DwNumPrefs),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPSearchPrefs)),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, [core::namedValue("DwNumPrefs", core::unsigned(DwNumPrefs))]).

clauses
    executeSearch(PszSearchFilter, PAttributeNames, DwNumberAttributes, PhSearchResult) :-
        VipHR000 = native:executeSearch(PszSearchFilter, PAttributeNames, DwNumberAttributes, PhSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native,
            [
                core::namedValue("PszSearchFilter", core::string(PszSearchFilter)),
                core::namedValue("DwNumberAttributes", core::unsigned(DwNumberAttributes))
            ]).

clauses
    abandonSearch(PhSearchResult) :-
        VipHR000 = native:abandonSearch(PhSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    getFirstRow(HSearchResult) :-
        VipHR000 = native:getFirstRow(HSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    getNextRow(HSearchResult) :-
        VipHR000 = native:getNextRow(HSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    getPreviousRow(HSearchResult) :-
        VipHR000 = native:getPreviousRow(HSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    getNextColumnName(HSearchHandle, PrologPpszColumnName) :-
        VipHR000 = native:getNextColumnName(HSearchHandle, ComPpszColumnName),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []),
        PrologPpszColumnName = comMemory::freestring(ComPpszColumnName, comMemory::release).

clauses
    getColumn(HSearchResult, SzColumnName, PrologPSearchColumn) :-
        ComPSearchColumn = uncheckedConvert(comAds_search_column, comMemory::allocAtomicZero(sizeOfDomain(comAds_search_column))),
        VipHR000 = native:getColumn(HSearchResult, SzColumnName, ComPSearchColumn),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, [core::namedValue("SzColumnName", core::string(SzColumnName))]),
        PrologPSearchColumn = comToProlog_ads_search_column(ComPSearchColumn, comMemory::releaseSubterms).

clauses
    freeColumn(PrologPSearchColumn) :-
        ComPSearchColumn = prologToCom_ads_search_column(PrologPSearchColumn),
        VipHR000 = native:freeColumn(ComPSearchColumn),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPSearchColumn)),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    closeSearchHandle(HSearchResult) :-
        VipHR000 = native:closeSearchHandle(HSearchResult),
        comExceptionCheck::check2(VipHR000, iDirectorySearch_native::iid, native, []).

clauses
    iDirectorySearch_native() = uncheckedConvert(iDirectorySearch_native, getIUnknown()).

end implement iDirectorySearch_import
