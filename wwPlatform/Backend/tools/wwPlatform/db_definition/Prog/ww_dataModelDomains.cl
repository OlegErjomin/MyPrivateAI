class staffrel
  open core, dataModelDomains

predicates
    tryGetDefaultEnumValue:(datamodelDomains::metavalueType, integer WrongValue) -> integer DefaultValue determ.

constants
    version_unknown: string ="unknown".

predicates
     optional_enum_nd:(string Domain [out], string Enum [out]) nondeterm.
predicates
    toTermOptInteger_OptEnumDomain:(string EnumName, string Encoding) -> core::optional{integer EnumCode}.

predicates
    toStrOptInteger_OptEnumDomain:(string EnumName,core::optional{integer EnumCode}) -> string EnumEncoding.




predicates

end class staffrel
