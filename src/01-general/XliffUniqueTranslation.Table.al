table 83752 "Xliff Unique Translation TLS"
{
    Caption = 'Xliff Unique Translations TLS';
    DataClassification = CustomerContent;
    DrillDownPageId = "Xliff Unique Translations TLS";
    LookupPageId = "Xliff Unique Translations TLS";
    Permissions =
        tabledata "Xliff Error Log TLS" = RD,
        tabledata "Xliff Unique Translation TLS" = RM;

    fields
    {
        field(1; Origin; Text[100])
        {
            Caption = 'Origin';
            TableRelation = "Xliff Origin TLS".Origin;
            ToolTip = 'Specifies the value of the Origin field.';
        }
        field(2; HashCode; Code[128])
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'HashCode';
        }
        field(9; "Key"; Text[2048])
        {
            Caption = 'Key';
            ToolTip = 'Specifies the value of the Key field.';
            trigger OnValidate()
            begin
                ValidateCaptions();
            end;
        }
        // field(10; "New Caption"; Boolean)
        // {
        //     Caption = 'New Caption';
        // }
        field(20; Priority; Integer)
        {
            Caption = 'Priority';
            ToolTip = 'Specifies the value of the Priority field.';
        }
        field(30; Issues; Integer)
        {
            Caption = 'Issues';
            ToolTip = 'Specifies the value of the Issues field.';
        }
        field(31; "Ignore Issues"; Boolean)
        {
            Caption = 'Ignore Issues';
            ToolTip = 'Specifies the value of the Ignore Issues field.';
        }
        field(100; "Caption ENU"; Text[2048])
        {
            Caption = 'Caption ENU';
            ToolTip = 'Specifies the value of the Caption ENU field.';
            trigger OnValidate()
            begin
                if Rec."Caption ENU" <> '' then
                    Rec."Caption ENU Modified" := true
                else
                    Rec."Caption ENU Modified" := false;

                ValidateCaptions();
            end;

        }
        field(110; "Caption NLD"; Text[2048])
        {
            Caption = 'Caption NLD';
            ToolTip = 'Specifies the value of the Caption NLD field.';
            trigger OnValidate()
            begin
                if Rec."Caption NLD" <> '' then
                    Rec."Caption NLD Modified" := true
                else
                    Rec."Caption NLD Modified" := false;

                ValidateCaptions();
            end;
        }
        field(120; "Caption DEU"; Text[2048])
        {
            Caption = 'Caption DEU';
            ToolTip = 'Specifies the value of the Caption DEU field.';
            trigger OnValidate()
            begin
                ValidateCaptions();
            end;

        }
        field(200; "Caption ENU Ok"; Boolean)
        {
            Caption = 'Caption ENU Ok';
            ToolTip = 'Specifies the value of the Caption ENU Ok field.';
        }
        field(210; "Caption NLD Ok"; Boolean)
        {
            Caption = 'Caption NLD Ok';
            ToolTip = 'Specifies the value of the Caption NLD Ok field.';
        }
        field(220; "Caption DEU Ok"; Boolean)
        {
            Caption = 'Caption DEU Ok';
            ToolTip = 'Specifies the value of the Caption DEU Ok field.';
        }
        field(300; "Caption ENU Modified"; Boolean)
        {
            Caption = 'Caption ENU Modified';
            ToolTip = 'Specifies the value of the Caption ENU Modified field.';
        }
        field(310; "Caption NLD Modified"; Boolean)
        {
            Caption = 'Caption NLD Modified';
            ToolTip = 'Specifies the value of the Caption NLD Modified field.';
        }
        field(320; "Caption DEU Modified"; Boolean)
        {
            Caption = 'Caption DEU Modified';
            ToolTip = 'Specifies the value of the Caption DEU Modified field.';
        }
        field(400; "Equal Captions"; Boolean)
        {
            Caption = 'Equal Captions';
            ToolTip = 'Specifies the value of the Equal Captions field.';
        }
        field(410; "Skip in Export"; Boolean)
        {
            Caption = 'Skip in Export';
            ToolTip = 'Specifies the value of the Skip in Export field.';
        }
        field(420; "Double Caption"; Boolean)
        {
            Caption = 'Double Caption';
            ToolTip = 'Specifies the value of the Double Caption field.';
        }
        field(500; "Prio Count"; Integer)
        {
            CalcFormula = count("Xliff Unique Translation TLS" where(HashCode = field(HashCode), Priority = filter(1 | 2)));
            Caption = 'Prio Count';
            Editable = false;
            FieldClass = FlowField;
            ToolTip = 'Specifies the value of the Prio Count field.';
        }
        field(666; "Source System Id"; Guid)
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'Source System Id';
        }
    }

    keys
    {
        key(PK; Origin, HashCode)
        {
            Clustered = true;
        }
        key(Prio; HashCode, Priority) { }
    }
    var
        XliffUniqTransHelper: Codeunit "Xliff Uniq. Trans. Helper TLS";

    trigger OnInsert()
    begin
        "Source System Id" := CreateGuid();
        ValidateCaptions();
    end;

    trigger OnModify()
    begin
        ValidateCaptions();
    end;

    trigger OnDelete()
    begin
        DeleteErrorLog();
    end;

    procedure CopyKeyToENU()
    begin
        Rec.Validate("Caption ENU", Rec.Key);
        Rec.Modify(true);
    end;

    procedure ValidateCaptions()
    begin
        XliffUniqTransHelper.ValidateCaptions(Rec);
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

    procedure IsBaseApplication(): Boolean
    begin
        exit(Rec.Origin = 'Base Application');
    end;

    procedure IsSystemApplication(): Boolean
    begin
        exit(Rec.Origin = 'System Application');
    end;

    procedure IsBusinessCentral(): Boolean
    begin
        exit(IsBaseApplication() or IsSystemApplication())
    end;

    procedure IsBluace(): Boolean
    begin
        exit((Rec.Origin = 'BouwVision') or (Rec.Origin = 'Bluace'));
    end;
}
