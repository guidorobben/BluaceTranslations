report 83753 "Xliff Delete Lines TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Delete Lines';
    Permissions = tabledata "Xliff Origin TLS" = R;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(OriginControl; Origin)
                    {
                        ApplicationArea = All;
                        Caption = 'Origin';
                        TableRelation = "Xliff Origin TLS".Origin;
                    }
                }
            }
        }
        actions
        {
            area(Processing) { }
        }
    }

    var
        Origin: Text[100];

    trigger OnPreReport()
    var
        XliffOrigin: Record "Xliff Origin TLS";
        NoOriginErr: Label 'Select an Origin to be deleted.';
    begin
        if Origin = '' then
            Error(NoOriginErr);

        XliffOrigin.Get(Origin);
        XliffOrigin.DeleteTranslations();
    end;
}
