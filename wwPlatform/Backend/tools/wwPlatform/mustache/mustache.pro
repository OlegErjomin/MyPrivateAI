%

namespace wwPlatform

implement mustache
    open core, pfc\log

clauses
    instantiate(Template, Params, ErrorLocation) = string::concat(Front, Instance, instantiate(Rest4, Params, ErrorLocation)) :-
        Pos1 = string::search(Template, "{{", string::caseInsensitive),
        string::front(Template, Pos1, Front, Rest1),
        string::front(Rest1, 2, _, Rest2),
        Pos2 = string::search(Rest2, "}}"),
        string::front(Rest2, Pos2, Field, Rest3),
        string::front(Rest3, 2, _, Rest4),
        if [Instance | _] =
                [ V ||
                    tuple(K, V) in Params,
                    string::equalIgnoreCase(K, Field)
                ]
        then
            succeed
        else
            log::writeF(log::error, "Field '{{%s}}' in Email template is not defined in data query (as ID)", Field),
            serviceException::userErrorF("Field '{{%s}}' in Email template is not defined in data query (as ID)", Field)
        end if,
        !.
    instantiate(Template, _Params, _) = Template.

end implement mustache
