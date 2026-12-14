/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectorySearch_import supports comInterface
    open activeds_types

predicates
    setSearchPreference : (ads_searchpref_info PSearchPrefs, unsigned DwNumPrefs).

predicates
    executeSearch : (string PszSearchFilter, pString PAttributeNames, unsigned DwNumberAttributes, pointer PhSearchResult [out]).

predicates
    abandonSearch : (pointer PhSearchResult).

predicates
    getFirstRow : (pointer HSearchResult).

predicates
    getNextRow : (pointer HSearchResult).

predicates
    getPreviousRow : (pointer HSearchResult).

predicates
    getNextColumnName : (pointer HSearchHandle, string PpszColumnName [out]).

predicates
    getColumn : (pointer HSearchResult, string SzColumnName, ads_search_column PSearchColumn [out]).

predicates
    freeColumn : (ads_search_column PSearchColumn).

predicates
    closeSearchHandle : (pointer HSearchResult).

predicates
    iDirectorySearch_native : () -> iDirectorySearch_native Native.

end interface iDirectorySearch_import
