codeunit 83750 "Google Translate Rest TLS"
{
    procedure Translate(inSourceLang: Text[10]; inTargetLang: Text[10]; inText: Text[2048]) outTransText: Text[2048]
    var
        // TokenName: Text[50];
        // Headers: HttpHeaders;
        RestClient: Codeunit "Rest Client";
        EndPoint: Text;
    begin
        HttpClient.DefaultRequestHeaders().Add('User-Agent', 'Dynamics 365');
        EndPoint := 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=%1&tl=%2&dt=t&q=%3';
        EndPoint := StrSubstNo(EndPoint, inSourceLang, inTargetLang, inText);
        TransText := RestClient.Get(EndPoint).GetContent().AsText();
        // if not HttpClient.Get(EndPoint, ResponseMessage) then
        //     Assert.Fail('The call to the web service failed.');

        // if not ResponseMessage.IsSuccessStatusCode then
        //     Error(ErrorInfo.Create(StrSubstNo('The web service returned an error message:\\' + 'Status code: %1\' + 'Description: %2', ResponseMessage.HttpStatusCode, ResponseMessage.ReasonPhrase)));

        // ResponseMessage.Content.ReadAs(TransText);
        outTransText := GetLines(TransText);
    end;

    local procedure GetLines(inTxt: Text) outTxt: Text
    var
        I: Integer;
    begin
        if CopyStr(inTxt, 1, 1) <> '[' then
            exit;

        while CopyStr(inTxt, 1, 1) = '[' do
            inTxt := DelChr(inTxt, '<', '[');
        inTxt := DelChr(inTxt, '<', '"');
        outTxt := CopyStr(inTxt, 1, StrPos(inTxt, '"') - 1);
        if StrPos(inTxt, '],[') > 0 then begin
            inTxt := CopyStr(inTxt, StrPos(inTxt, '],[') + 3);
            inTxt := DelChr(inTxt, '<', '"');
            outTxt += CopyStr(inTxt, 1, StrPos(inTxt, '"') - 1);
        end;

        for I := 1 to 5 do
            outTxt := DelChr(outTxt, '>', '[');
    end;

    var
        HttpClient: HttpClient;
        TransText: Text;
}