table 83753 "Xliff Ignore Error TLS"
{
    Caption = 'Xliff Ignore Error';
    DataClassification = CustomerContent;
    DrillDownPageId = "Xliff Ignore Error TLS";
    LookupPageId = "Xliff Ignore Error TLS";
    Permissions =
        tabledata "Xliff Ignore Error TLS" = RID;

    fields
    {
        field(1; Origin; Text[100])
        {
            Caption = 'Origin';
            ToolTip = 'Specifies the value of the Origin field.';
        }
        field(2; HashCode; Code[128])
        {
            Caption = 'HashCode';
            ToolTip = 'Specifies the value of the HashCode field.';
        }
    }

    keys
    {
        key(PK; Origin, HashCode)
        {
            Clustered = true;
        }
    }

    procedure IgnoreErrors(pOrigin: Text[100]; pHashCode: Code[128])
    var
        XliffIgnoreError: Record "Xliff Ignore Error TLS";
    begin
        XliffIgnoreError.Init();
        XliffIgnoreError.Validate(Origin, pOrigin);
        XliffIgnoreError.Validate(HashCode, pHashCode);
        XliffIgnoreError.Insert(true);
    end;

    procedure RemoveIgnore(pOrigin: Text[100]; pHashCode: Code[128])
    var
        XliffIgnoreError: Record "Xliff Ignore Error TLS";
    begin
        XliffIgnoreError.SetRange(Origin, pOrigin);
        XliffIgnoreError.SetRange(HashCode, pHashCode);
        XliffIgnoreError.DeleteAll(true);
    end;
}
