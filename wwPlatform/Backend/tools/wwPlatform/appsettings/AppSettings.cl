% Copyright PDC

namespace wwPlatform

class appSettings
    open core

domains
    elem =
        % Leo: This is a bad domain name - tells nothing....
        % Used for multiField
        null;
        % Label is shown on line before the value
        twolineelem(string Label);
        % Label is shown first on line, then control for value
        onelineelem(string Label);
        % This is used to allign values for multiple settings
        inlineelem(string Label, integer SpaceForInlineLayout, string Description);
        % Adds hover help to any of the above. Wrapping rather than a fourth argument on each
        % alternative, because a domain alternative cannot be overloaded on arity - this way the
        % existing call sites are untouched. inlineelem's own Description is overridden by HelpText.
        help(elem Element, string HelpText).

domains
    layout = layout(string LayoutKey, string Title, elem Element).

domains
    integerDef =
        default(integer);
        min(integer);
        max(integer);
        validate(predicate{odbcConnection, integer});
        apply(predicate{odbcConnection, integer Arg}).

domains
    unsignedDef =
        default(unsigned);
        min(unsigned);
        max(unsigned);
        validate(predicate{odbcConnection, unsigned});
        apply(predicate{odbcConnection, unsigned Arg}).

domains
    realDef =
        default(real);
        min(real);
        max(real);
        validate(predicate{odbcConnection, real});
        apply(predicate{odbcConnection, real Arg}).

domains
    stringDef =
        default(string);
        maxlength(charCount);
        encrypt(boolean);
        password(boolean);
        memberof(string*);
        validate(predicate{odbcConnection, string});
        apply(predicate{odbcConnection, string Arg}).

domains
    booleanDef =
        default(boolean);
        apply(predicate{odbcConnection, boolean Arg}).

domains
    selectDef =
        optlist(string Key, string* Parameters);
        apply(predicate{odbcConnection, string Arg}).

domains
    themeDef =
        optlist(string Key, string* Parameters);
        apply(predicate{odbcConnection, string Arg}).

domains
    wsDef = apply(predicate{odbcConnection, string Arg}).

domains
    editDef =
        default(string);
        optlist(string Key, string* Value);
        apply(predicate{odbcConnection, string Arg}).

domains
    timeZoneDef =
        default(string);
        apply(predicate{odbcConnection, string Arg}).

domains
    menuDef =
        default(string);
        apply(predicate{odbcConnection, string Arg}).

domains
    buttonDef = default(string).

% This defines the Setting value with type and a number of contraints validationpredicate, apply predicate etc.
domains
    settingDef =
        int(integerDef* Defs);
        unsignedInt(unsignedDef* Defs);
        real(realDef* Defs);
        str(stringDef* Defs);
        bool(booleanDef* Defs);
        select(selectDef* Defs);
        theme(themeDef* Defs);
        workspace(wsDef* Defs);
        edit(editDef* Defs);
        timeZone(timeZoneDef* Defs);
        customMenu(menuDef* Defs);
        button(buttonDef* Defs);
        multiField(settingDef* SettingDefs, layout* SettingLayouts, string Default, function{string, boolean, optional{string}} ValidateAndApplyFunc).

% This define a Setting value. Key is an unique name that identifies the setting. settingDef defines the value, and Layout how it will be displayed
domains
    setting = setting(string Key, settingDef ValueDefinition, layout Layout).

predicates
    init : (odbcConnection ODBCConnection, boolean IsService).
    register : (odbcConnection, setting*).
    getGUIDescription : () -> string Value.
    setKeyValue : (odbcConnection, string Key, string Value, optional{string} EnvVarValue, integer CurrentUser) -> optional{string Error}.
    getKeyValue : (string Key) -> string Value.
    getKeyValues : (string* Key) -> tuple{string Key, string Value, string EnvVarName}*.
    dummyValidate : (string Param) -> optional{string ErrorMesage}.
    import : (odbcConnection ODBCConnection, tuple{string Key, string Value, string EnvVarValue}* AppSettingsList, integer Version, integer UserID)
        -> setM{tuple{boolean Error, string Msg}} MsgList.
    convertWSForExport : (odbcConnection ODBCConnection, string Key, string Value, jsonObject Object).
    convertWSMobileForExport : (odbcConnection ODBCConnection, string Key, string Value, jsonObject Object).
    convertThemesForExport : (odbcConnection ODBCConnection, string Key, string Value, jsonObject Object).
    convertCustomMenuForExport : (odbcConnection ODBCConnection, string Key, string Value, jsonObject Object).

properties
    jsonVersion : integer.

end class appSettings
