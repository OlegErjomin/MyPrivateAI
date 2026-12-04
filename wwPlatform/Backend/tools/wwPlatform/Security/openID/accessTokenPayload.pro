namespace wwPlatform

implement accessTokenPayload
    open core

facts
    unique_name : optional{string}.
    upn : optional{string}.

clauses
    new(JsonString) :-
        JsonObject = jsonObject::fromString(JsonString),
        unique_name := JsonObject:get_string_optional("unique_name"),
        upn := JsonObject:get_string_optional("upn").

end implement accessTokenPayload
