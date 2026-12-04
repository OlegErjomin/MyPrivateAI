% Copyright PDC

class sendemail

predicates
    sendEmail : (string8 SMTPServer, string8 EmailFrom, string8 EmailTo, string8 EmailCC, string8 EmailSubject, string EmailBody, integer Port,
        string8 UserId, string8 Psw) -> string8 language stdcall as "sendEmail".
    % sendEmail spec from sendemail.dll

end class sendemail
