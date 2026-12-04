/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iDirectorySearch_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iDirectorySearch_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iDirectorySearch_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iDirectorySearch_native::iid, TraceId).

clauses
    setSearchPreference(ComPSearchPrefs, ComDwNumPrefs) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPSearchPrefs = comToProlog_ads_searchpref_info(ComPSearchPrefs, comMemory::keep),
            implementation_fact:iDirectorySearch_setSearchPreference(PrologPSearchPrefs, ComDwNumPrefs),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    executeSearch(ComPszSearchFilter, ComPAttributeNames, ComDwNumberAttributes, PhSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszSearchFilter = comMemory::freestring(ComPszSearchFilter, comMemory::keep),
            implementation_fact:iDirectorySearch_executeSearch(PrologPszSearchFilter, ComPAttributeNames, ComDwNumberAttributes,
                PhSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PhSearchResult = ::null
        end try.

clauses
    abandonSearch(ComPhSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_abandonSearch(ComPhSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getFirstRow(ComHSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_getFirstRow(ComHSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getNextRow(ComHSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_getNextRow(ComHSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getPreviousRow(ComHSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_getPreviousRow(ComHSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getNextColumnName(ComHSearchHandle, ComPpszColumnName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_getNextColumnName(ComHSearchHandle, PrologPpszColumnName),
            ComPpszColumnName = comMemory::allocstring(PrologPpszColumnName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPpszColumnName = uncheckedConvert(string, ::null)
        end try.

clauses
    getColumn(ComHSearchResult, ComSzColumnName, ComPSearchColumn) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologSzColumnName = comMemory::freestring(ComSzColumnName, comMemory::keep),
            implementation_fact:iDirectorySearch_getColumn(ComHSearchResult, PrologSzColumnName, PrologPSearchColumn),
            ComoutPSearchColumn = prologToCom_ads_search_column(PrologPSearchColumn),
            comMemory::copy(ComPSearchColumn, ComoutPSearchColumn, sizeOfDomain(comAds_search_column)),
            comMemory::taskMemFree(ComoutPSearchColumn),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    freeColumn(ComPSearchColumn) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPSearchColumn = comToProlog_ads_search_column(ComPSearchColumn, comMemory::keep),
            implementation_fact:iDirectorySearch_freeColumn(PrologPSearchColumn),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    closeSearchHandle(ComHSearchResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySearch_closeSearchHandle(ComHSearchResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iDirectorySearch_export
