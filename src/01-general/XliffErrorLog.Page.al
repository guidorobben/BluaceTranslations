page 83752 "Xliff Error Log TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Error Log';
    PageType = List;
    Permissions =
        tabledata "Xliff All Translation TLS" = R,
        tabledata "Xliff Error Log TLS" = RIMD,
        tabledata "Xliff Ignore Error TLS" = R;
    SourceTable = "Xliff Error Log TLS";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Source System Id"; Rec."Source System Id") { }
                field("Error No."; Rec."Error No.") { }
                field("Error Text"; Rec."Error Text") { }
                field("Record Id"; Rec."Record Id") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(IgnoreErrors)
            {
                Caption = 'Ignore Errors';
                Image = ErrorLog;

                trigger OnAction()
                begin
                    SaveIgnoreErrors();
                end;
            }
        }
    }

    local procedure SaveIgnoreErrors()
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffIgnoreError: Record "Xliff Ignore Error TLS";
    begin
        XliffAllTranslation.SetRange("Source System Id", Rec."Source System Id");
        XliffAllTranslation.SetLoadFields(Origin, HashCode);
        if XliffAllTranslation.FindFirst() then
            XliffIgnoreError.IgnoreErrors(XliffAllTranslation.Origin, XliffAllTranslation.HashCode);
    end;
}
