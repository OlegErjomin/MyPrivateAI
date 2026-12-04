/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iDirectorySearch_impl
    open activeds_types

predicates
    iDirectorySearch_setSearchPreference : (ads_searchpref_info PSearchPrefs, unsigned DwNumPrefs).

predicates
    iDirectorySearch_executeSearch : (
        string PszSearchFilter,
        pString PAttributeNames,
        unsigned DwNumberAttributes,
        pointer PhSearchResult [out]).

predicates
    iDirectorySearch_abandonSearch : (pointer PhSearchResult).

predicates
    iDirectorySearch_getFirstRow : (pointer HSearchResult).

predicates
    iDirectorySearch_getNextRow : (pointer HSearchResult).

predicates
    iDirectorySearch_getPreviousRow : (pointer HSearchResult).

predicates
    iDirectorySearch_getNextColumnName : (pointer HSearchHandle, string PpszColumnName [out]).

predicates
    iDirectorySearch_getColumn : (pointer HSearchResult, string SzColumnName, ads_search_column PSearchColumn [out]).

predicates
    iDirectorySearch_freeColumn : (ads_search_column PSearchColumn).

predicates
    iDirectorySearch_closeSearchHandle : (pointer HSearchResult).

end interface iDirectorySearch_impl
