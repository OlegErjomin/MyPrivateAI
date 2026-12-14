% Copyright PDC

implement userProfile

% The default values for userProfile fields
facts
    login : string := "".
    displayName : string := "".
    eMail : string := "".
    id : string := "".
    imageUrl : string := "".
    authenticatedBy : string := "".

clauses
    toJson() = J :-
        J = jsonObject::new(),
        J:set_string("id",
            if id <> "" then
                id
            else
                "-1"
            end if),
        J:set_string("un",
            if login <> "" then
                login
            else
                "noname"
            end if),
        J:set_string("dn",
            if displayName <> "" then
                displayName
            else
                "noname"
            end if),
        if eMail <> "" then
            J:set_string("email", eMail)
        end if,
        if imageUrl <> "" then
            J:set_string("img", imageUrl)
        end if,
        if authenticatedBy <> "" then
            J:set_string("authType", authenticatedBy)
        end if.

end implement userProfile
