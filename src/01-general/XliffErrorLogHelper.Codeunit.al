codeunit 83752 "Xliff Error Log Helper TLS"
{
    Permissions = tabledata "Xliff Error Log TLS" = RI;

    procedure AddError(var XliffErrorLog: Record "Xliff Error Log TLS"; SourceSystemId: Guid; ErrorText: Text[1024]; SourceRecordId: RecordId)
    var
        ErrorNo: Integer;
    begin
        if ErrorText = '' then
            exit;

        XliffErrorLog.Init();
        XliffErrorLog.Validate("Source System Id", SourceSystemId);
        ErrorNo := GetNewErrorNo(XliffErrorLog);
        XliffErrorLog.Validate("Error No.", ErrorNo);
        XliffErrorLog.Validate("Error Text", ErrorText);
        XliffErrorLog.Validate("Record Id", SourceRecordId);
        XliffErrorLog.Insert(true);
    end;

    procedure GetNewErrorNo(var XliffErrorLog: Record "Xliff Error Log TLS") NewErrorNo: Integer
    begin
        XliffErrorLog.SetRange("Source System Id", XliffErrorLog."Source System Id");
        if XliffErrorLog.FindLast() then
            NewErrorNo := XliffErrorLog."Error No.";
        NewErrorNo += 1;
    end;
}
