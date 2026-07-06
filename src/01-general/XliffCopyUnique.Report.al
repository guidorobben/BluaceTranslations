report 83752 "Xliff Copy Unique TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Copy Unique';
    ProcessingOnly = true;
    UsageCategory = None;

    var
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        GlobalOrigin: Text[100];

    trigger OnPreReport()
    begin
        XliffAllTranslationHlp.CopyUniqueValues(GlobalOrigin);
    end;

    procedure SetOrigin(Origin: Text)
    begin
        GlobalOrigin := CopyStr(Origin, 1, MaxStrLen(GlobalOrigin));
    end;
}
