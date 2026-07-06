table 83751 "Xliff Error Log TLS"
{
    Caption = 'Xliff Error Log';
    DataClassification = CustomerContent;
    DrillDownPageId = "Xliff Error Log TLS";
    LookupPageId = "Xliff Error Log TLS";
    Permissions = tabledata "Xliff Error Log TLS" = RD;

    fields
    {
        field(1; "Source System Id"; Guid)
        {
            Caption = 'Source System Id';
            ToolTip = 'Specifies the value of the Source System Id field.';
        }
        field(2; "Error No."; Integer)
        {
            Caption = 'Error No.';
            ToolTip = 'Specifies the value of the Error No. field.';
        }
        field(10; "Error Text"; Text[1024])
        {
            Caption = 'Error Text';
            ToolTip = 'Specifies the value of the Error Text field.';
        }
        field(20; "Record Id"; RecordId)
        {
            Caption = 'Record Id';
            ToolTip = 'Specifies the value of the Record Id field.';
        }
    }

    keys
    {
        key(PK; "Source System Id", "Error No.")
        {
            Clustered = true;
        }
    }
    var
        XliffErrorLogHelper: Codeunit "Xliff Error Log Helper TLS";

    procedure AddError(SourceSystemId: Guid; ErrorText: Text[1024])
    var
        EmptyRecordID: RecordId;
    begin
        XliffErrorLogHelper.AddError(Rec, SourceSystemId, ErrorText, EmptyRecordID);
    end;

    procedure ClearErrors(SourceSystemId: Guid)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
    begin
        if IsNullGuid(SourceSystemId) then
            exit;

        XliffErrorLog.SetRange("Source System Id", SourceSystemId);
        XliffErrorLog.DeleteAll(false);
    end;
}
