% Copyright (c) PDC A/S

namespace wwPlatform

implement googleReCaptcha
    open core, json

clauses
    verify(AppSecretKey, Token) = tuple(Succeeded, Error) :-
        try
            Req = msxml_HTTP_api::newXmlhttp60(),
            URL = string::format("https://www.google.com/recaptcha/api/siteverify?secret=%&response=%", AppSecretKey, Token),
            Req:open_predicate("POST", URL, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
            Req:setRequestHeader("Content-Type", "application/json; charset=utf-8"),
            Req:send(comDomains::string("")),
            JsonStr = Req:responseText,
            if o(Json) = json::fromString(JsonStr, "") then
                Succeeded = Json:get_boolean("success"),
                if true = Succeeded then
                    Error = ""
                else
                    ECV = Json:get_array_optional("error-codes"),
                    if some(ErrorCodeValues) = ECV then
                        Errors = [ ErrorCode || s(ErrorCode) in ErrorCodeValues ],
                        Error = string::concatWithDelimiter(Errors, ";")
                    else
                        Error = "Unknown error"
                    end if
                end if
            else
                Succeeded = false,
                Error = "Malformed response"
            end if
        catch TraceId do
            %
            exception::continue_user(TraceId, "Failed to verify reCAPTCHA token")
        end try.

end implement googleReCaptcha
