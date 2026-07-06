table 83755 "Xliff Origin TLS"
{
    Caption = 'Xliff Origin';
    DataClassification = CustomerContent;
    DrillDownPageId = "Xliff Origins TLS";
    LookupPageId = "Xliff Origins TLS";

    fields
    {
        field(1; Origin; Text[100])
        {
            Caption = 'Origin';
            NotBlank = true;
            ToolTip = 'Specifies the value of the Origin field.';
        }
        field(10; "Enabled for Export"; Boolean)
        {
            Caption = 'Enabled for Export';
            ToolTip = 'Specifies the value of the Enabled for Export field.';
        }
        field(20; Editable; Boolean)
        {
            Caption = 'Editable';
            ToolTip = 'Specifies the value of the Editable field.';
        }
        field(30; Priority; Integer)
        {
            Caption = 'Priority';
            ToolTip = 'Specifies the value of the Priority field.';
        }
        field(100; "Target File ENU"; Text[10])
        {
            Caption = 'Target File ENU';
            ToolTip = 'Specifies the value of the Target File ENU field.';
        }
        field(110; "Target File NLD"; Text[10])
        {
            Caption = 'Target File NLD';
            ToolTip = 'Specifies the value of the Target File NLD field.';
        }
        field(120; "Target File DEU"; Text[10])
        {
            Caption = 'Target File DEU';
            ToolTip = 'Specifies the value of the Target File DEU field.';
        }
        field(200; "Process ENU"; Boolean)
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'Process ENU';
        }
        field(210; "Process NLD"; Boolean)
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'Process NLD';
        }
        field(220; "Process DEU"; Boolean)
        {
            AllowInCustomizations = AsReadWrite;
            Caption = 'Process DEU';
            ToolTip = 'Specifies the value of the Process DEU field.';
        }
    }

    keys
    {
        key(PK; Origin)
        {
            Clustered = true;
        }
    }

    var
        XliffOriginHelper: Codeunit "Xliff Origin Helper TLS";

    procedure BaseApplicaton(): Text[100]
    begin
        exit('Base Application');
    end;

    procedure SystemApplication(): Text[100]
    begin
        exit('System Application');
    end;

    procedure BouwVision(): Text[100]
    begin
        exit('BouwVision Source');
    end;

    procedure Bluace(): Text[100]
    begin
        exit('Bluace Source');
    end;

    procedure IsSourceOrigin(CurrentOrigin: Text[100]) Result: Boolean
    begin
        if (CurrentOrigin = BaseApplicaton()) or (CurrentOrigin = SystemApplication()) or (CurrentOrigin = Bluace()) or (CurrentOrigin = BouwVision()) then
            exit(true);
    end;

    procedure DeleteTranslations()
    begin
        XliffOriginHelper.DeleteTranslations(Rec.Origin);
    end;

    procedure ConvertToG(Filename: Text) FilenameG: Text
    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        Lang: Text;
    begin
        Lang := BluaceFunctions.RightStr(Filename, 6);
        Lang := UpperCase(Lang);

        if Lang = '.G.XLF' then
            exit(Filename);


        FilenameG := Filename;
        Lang := BluaceFunctions.RightStr(FilenameG, 8);
        BluaceFunctions.ReplaceStr(FilenameG, Lang, '.g.xlf', true);
    end;
}
