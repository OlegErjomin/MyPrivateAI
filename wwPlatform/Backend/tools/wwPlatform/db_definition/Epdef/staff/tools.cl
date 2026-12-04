class tools
    open core

predicates
tokenlist_fast : (string,string*)
procedure (i,o).
tokenlist_slow : (string,string*)
procedure (i,o).
% Errors: tool_error_overflow_tokenlist
%         overflow errors
%         string overflow error

fronttokenstring : (string, string) -> string                                      determ (i,o).
% find_max_long(LongList, Unsigned index,Integer)                                - (i,o,o)

tool_value_str : (val::value,val::value_quote_type) -> string.

tool_str_value : (string,val::valueType, val::value)
procedure (i,i,o).

end class tools