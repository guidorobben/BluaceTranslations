table 83750 "Xliff All Translation TLS"
{
    Caption = 'Xliff All Translations';
    DataClassification = CustomerContent;
    DrillDownPageId = "Xliff Translations TLS";
    LookupPageId = "Xliff Translations TLS";
    Permissions =
        tabledata "Xliff All Translation TLS" = R,
        tabledata "Xliff Error Log TLS" = RD;

    fields
    {
        field(1; Origin; Text[100])
        {
            Caption = 'Origin';
            TableRelation = "Xliff Origin TLS".Origin;
            ToolTip = 'Specifies the value of the Origin field.';
        }
        field(2; "Line No."; Integer)
        {
            AllowInCustomizations = Never;
            Caption = 'Line No.';
        }
        field(10; "Key"; Text[2048])
        {
            Caption = 'Key';
            ToolTip = 'Specifies the value of the Key field.';
        }
        field(20; "Caption ENU"; Text[2048])
        {
            Caption = 'Caption ENU';
            ToolTip = 'Specifies the value of the Caption ENU field.';
        }
        field(30; "Caption NLD"; Text[2048])
        {
            Caption = 'Caption NLD';
            ToolTip = 'Specifies the value of the Caption NLD field.';
        }
        field(40; "Caption DEU"; Text[2048])
        {
            Caption = 'Caption DEU';
            ToolTip = 'Specifies the value of the Caption DEU field.';
        }
        field(50; Issues; Integer)
        {
            Caption = 'Issues';
            ToolTip = 'Specifies the value of the Issues field.';
        }
        field(51; "Ignore Issues"; Boolean)
        {
            CalcFormula = exist("Xliff Ignore Error TLS" where(Origin = field(Origin), HashCode = field(HashCode)));
            Caption = 'Ignore Issues';
            Editable = false;
            FieldClass = FlowField;
            ToolTip = 'Specifies the value of the Ignore Issues field.';
        }
        field(100; "Note Xliff"; Text[250])
        {
            Caption = 'Note Xliff';
            ToolTip = 'Specifies the value of the Note Xliff field.';
        }
        field(110; "al-object-target"; Text[50])
        {
            Caption = 'al-object-target';
            ToolTip = 'Specifies the value of the al-object-target field.';
        }
        field(120; "Node Developer"; Text[1024])
        {
            Caption = 'Node Developer';
            ToolTip = 'Specifies the value of the Node Developer field.';
        }
        field(130; Property; Text[100])
        {
            Caption = 'Property';
            ToolTip = 'Specifies the value of the Property field.';
        }
        field(140; "Property Sub Type"; Text[10])
        {
            Caption = 'Property Sub Type';
            ToolTip = 'Specifies the value of the Property Sub Type field.';
        }
        field(150; maxwidth; Text[30])
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'maxwidth';
        }
        field(210; Editable; Boolean)
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'Editable';
        }
        field(220; "trans-unit id"; Text[100])
        {
            Caption = 'trans-unit id';
            ToolTip = 'Specifies the value of the trans-unit id field.';
        }
        field(230; HashCode; Code[128])
        {
            Caption = 'HashCode';
            ToolTip = 'Specifies the value of the HashCode field.';
        }
        field(666; "Source System Id"; Guid)
        {
            AllowInCustomizations = Never;
            Caption = 'Source System Id';
        }
    }

    keys
    {
        key(PK; Origin, "Line No.")
        {
            Clustered = true;
        }
        key(TransUnit; Origin, "trans-unit id") { }
        key(Hash; HashCode) { }
    }

    trigger OnInsert()
    begin
        "Source System Id" := CreateGuid();
    end;

    trigger OnDelete()
    begin
        DeleteErrorLog();
    end;

    procedure IsTooltip(): Boolean
    begin
        exit(UpperCase(Rec.Property) = 'TOOLTIP');
    end;

    procedure IsLabel(): Boolean
    begin
        exit(UpperCase(Rec.Property) = 'LABEL');
    end;

    procedure IsLabelErr(): Boolean
    begin
        exit(UpperCase(Rec."Property Sub Type") = 'ERR');
    end;

    local procedure DeleteErrorLog()
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
    begin
        if IsNullGuid(Rec."Source System Id") then
            exit;

        XliffErrorLog.SetRange("Source System Id", Rec."Source System Id");
        XliffErrorLog.DeleteAll(false);
    end;

    procedure CopyUniqueValues(CurrentOrigin: Text[100])
    var
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
    begin
        XliffAllTranslationHlp.CopyUniqueValues(CurrentOrigin);
    end;
}
