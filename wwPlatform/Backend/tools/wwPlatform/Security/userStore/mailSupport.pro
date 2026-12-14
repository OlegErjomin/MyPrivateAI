% Copyright PDC

namespace wwPlatform

implement mailSupport
    open wwPlatform, appSettings

class facts
    smtp_server : string := "".
    % smtp.gmail.com
    smtp_port : unsigned := 25.
    % smtp.gmail.com:465 (SSL) smtp.gmail.com:587 (TLS)
    login_name : string := "".
    password : string := "".
    authenticate : boolean := false.

clauses
    init(ODBCConnection) :-
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/MailServer", str([default("mail.domain.suffix"), maxlength(1024), apply({ (_, Val) :- smtp_server := Val })]),
                    layout("email", "EMail",
                        help(inlineelem("SMTP server", 200, ""),
                            "Host name of the mail server used for all outgoing email from this site, for example smtp.pdc.com."))),
                setting("Authentication/VTest", button([default("Test Email Sending")]),
                    layout("email", "EMail",
                        help(inlineelem("Test the mail settings", 100, ""), "Sends one message using the settings above so you can check them."))),
                setting("Authentication/U1AuthenticateSMTPServer", bool([default(false), apply({ (_, Val) :- authenticate := Val })]),
                    layout("email", "EMail",
                        help(inlineelem("Mail server requires a user name and password", 200, ""),
                            "On: sign in to the mail server with the credentials below. Off: send without authenticating, which most internal relays accept."))),
                setting("Authentication/U2UserName", str([default(""), maxlength(1024), apply({ (_, Val) :- login_name := Val })]),
                    layout("email", "EMail", help(inlineelem("SMTP user name", 200, ""), "Used only when the mail server requires authentication."))),
                setting("Authentication/U3UserPassword",
                    str([default("null"), encrypt(true), password(true), maxlength(1024), apply({ (_, Val) :- password := Val })]),
                    layout("email", "EMail",
                        help(inlineelem("SMTP password", 200, ""),
                            "Stored encrypted and never shown again. Used only when the mail server requires authentication."))),
                setting("Authentication/U4SMTPPort", unsignedInt([default(25), min(1), max(9999), apply({ (_, Val) :- smtp_port := Val })]),
                    layout("email", "EMail",
                        help(inlineelem("SMTP port", 200, ""), "Port 25 for a plain internal relay, 587 for TLS, 465 for SSL. 1 to 9999; default 25.")))
            ]).

clauses
    sendMessage(Template, To, Cc, From, Subject, Subst) :-
        sendEmailMessage(Template, To, Cc, From, smtp_server, authenticate, login_name, password, uncheckedConvert(integer, smtp_port), Subject,
            Subst).

clauses
    sendEmailMessage(Template, To, Cc, From, MailServer, Authenticate, UserName, Password, SMTPPort, Subject, Subst) :-
        checkSendEmailPresence(),
        ToEmail = if list::length(To) >= 1 then list::nth(0, To) else serviceException::userError("Email recipient is not specified") end if,
        CCEmail = if list::length(CC) >= 1 then list::nth(0, CC) else "" end if,
        MessageBody = composeMessage(Template, Subst),
        BaseURL0 = getKeyValue("Authentication/VVRealURL"),
        BaseURL = if string::hasSuffix(BaseURL0, "/") then BaseUrl0 else string::concat(BaseURL0, "/") end if,
        HTML = string::format(@"<html>
<head>
<meta http-equiv=""Content-Type"" Content=""text/html; charset=utf-8"">
<base href=""%"" >
</head>
<body>
%
</body>
</html>",
                BaseURL, MessageBody),
        EmptyStr = string8::toUtf8(""),
        LoginName = if Authenticate = true then string8::toUtf8(UserName) else EmptyStr end if,
        Psw = if Authenticate = true then string8::toUtf8(Password) else EmptyStr end if,
        ReturnStr =
            sendemail::sendEmail(string8::toUtf8(MailServer), string8::toUtf8(From), string8::toUtf8(ToEmail), string8::toUtf8(CCEmail),
                string8::toUtf8(Subject), HTML, SMTPPort, LoginName, Psw),
        ErrorMsg = string8::fromUtf8(ReturnStr),
        if ErrorMsg <> "" then
            serviceException::infrastructureError(ErrorMsg)
        end if.

class predicates
    checkSendEmailPresence : ().
clauses
    checkSendEmailPresence() :-
        HModule = exe_native::loadLibrary("SendEmail.dll"),
        _ = exe_native::freeLibrary(HModule),
        if HModule = nullHandle then
            serviceException::infrastructureError("SendEmail.dll module cannot be found")
        end if.

class predicates
    composeMessage : (string Template, map{string, string} Subst) -> string MessageBody.
clauses
    composeMessage(Template, Subst) = templates::expand(Template, Subst).

end implement mailSupport
