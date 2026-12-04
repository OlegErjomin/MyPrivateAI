% Copyright Prolog Development Center A/S.

implement mailSupport
    open webWorkspace, appSettings

constants
    initialText = "Please enter mail template".

class facts
    mail_relay : string := "".
    % mailgw.pdc.xx
    mail_from : string := "".
    %leo@pdc.dk
    welcome_email_template : string := "".
    welcome_new_pw_email_template : string := "".
    logininfo_email_template : string := "".
    password_reset_email_template : string := "".

clauses
    init(ODBCConnection) :-
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/MailServer", simplefield(null, "Authentication/MailServer", "_common/platform/ts/StringField", [], []),
                    layout("authentication", "Authentication",
                        [onelinedescrelem("Authentication/MailServer", "parameter", "Mail Server", 200, "")]),
                    stringDefault("mail.pdc.xx"), maxlength(1024), { (Val) :- mail_relay := Val }),
                setting("Authentication/ReplyEmail", simplefield(null, "Authentication/ReplyEmail", "_common/platform/ts/StringField", [], []),
                    layout("authentication", "Authentication",
                        [onelinedescrelem("Authentication/ReplyEmail", "parameter", "Reply Email", 200, "")]),
                    stringDefault("leo@pdc.dk"), maxlength(1024), { (Val) :- mail_from := Val }),
                setting("Mail Templates/WelcomeEmail", simplefield(null, "Mail Templates/WelcomeEmail", "_common/application/ts/CKEditField", [], []),
                    layout("mailtemplates", "Mail Templates", [elem("Welcome Email", "label", "Mail Templates/WelcomeEmail", "parameter")]),
                    stringDefault(initialText), maxlength(1024), { (Val) :- welcome_email_template := Val }),
                setting("Mail Templates/WelcomeNewPWEmail", simplefield(null, "Mail Templates/WelcomeNewPWEmail", "_common/application/ts/CKEditField", [], []),
                    layout("mailtemplates", "Mail Templates", [elem("New Password", "label", "Mail Templates/WelcomeNewPWEmail", "parameter")]),
                    stringDefault(initialText), maxlength(1024), { (Val) :- welcome_new_pw_email_template := Val }),
                setting("Mail Templates/LoginEmail", simplefield(null, "Mail Templates/LoginEmail", "_common/application/ts/CKEditField", [], []),
                    layout("mailtemplates", "Mail Templates", [elem("Login Info", "label", "Mail Templates/LoginEmail", "parameter")]),
                    stringDefault(initialText), maxlength(1024), { (Val) :- logininfo_email_template := Val }),
                setting("Mail Templates/PasswordResetEmail", simplefield(null, "Mail Templates/PasswordResetEmail", "_common/application/ts/CKEditField", [], []),
                    layout("mailtemplates", "Mail Templates", [elem("Password Reset", "label", "Mail Templates/PasswordResetEmail", "parameter")]),
                    stringDefault(initialText), maxlength(1024), { (Val) :- password_reset_email_template := Val })
            ]).

clauses
    sendMessage(Template, To, Cc, From, Subject, Subst) :-
        MessageBody = composeMessage(Template, Subst),
        MailFrom = if From = "" then mail_from else From end if,
        Mail = sendMail_smtp::new(mail_relay),
        Mail:setContentType("text/html"),
        Mail:send(To, Cc, MailFrom, Subject, MessageBody).

class predicates
    composeMessage : (string Template, mapM{string, string} Subst) -> string MessageBody.
clauses
    composeMessage(Template, Subst) = templates::expand(Template, Subst).

end implement mailSupport
