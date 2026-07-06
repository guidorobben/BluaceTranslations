codeunit 83758 "Xliff Origin Helper TLS"
{
    Permissions =
        tabledata "Xliff All Translation TLS" = RD,
        tabledata "Xliff Origin TLS" = RI,
        tabledata "Xliff Unique Translation TLS" = RD;

    procedure AddOrigin(Origin: Text[100]) OriginExists: Boolean
    var
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        if not XliffOrigin.Get(Origin) then begin
            Clear(XliffOrigin);
            XliffOrigin.Reset();
            XliffOrigin.Init();
            XliffOrigin.Origin := Origin;

            case Origin of
                XliffOrigin.Bluace(),
                XliffOrigin.BouwVision():
                    begin
                        XliffOrigin."Enabled for Export" := false;
                        XliffOrigin.Priority := 1;
                    end;
                XliffOrigin.BaseApplicaton():
                    begin
                        XliffOrigin."Enabled for Export" := false;
                        XliffOrigin.Priority := 2;
                    end;
                XliffOrigin.SystemApplication():
                    begin
                        XliffOrigin."Enabled for Export" := false;
                        XliffOrigin.Priority := 3;
                    end;
                else begin
                    XliffOrigin."Enabled for Export" := true;
                    XliffOrigin.Priority := 100;
                    XliffOrigin.Editable := true;
                end;
            end;

            XliffOrigin.Insert(false);

            OriginExists := false;
        end else
            OriginExists := true;
    end;

    procedure DeleteTranslations(Origin: Text[100])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        ConfirmManagement: Codeunit "Confirm Management";
        DeleteStatusDialog: Dialog;
        DeleteSourceLbl: Label 'The %1 is a source origin. Are you sure you want to delete it?', Comment = '%1=Origin';
        DeletingLinesLbl: Label 'Deleting %1. One moment please.', Comment = '%1=Origin';
    begin
        if Origin = '' then
            exit;

        if XliffOrigin.IsSourceOrigin(Origin) then
            if not ConfirmManagement.GetResponseOrDefault(StrSubstNo(DeleteSourceLbl, Origin), true) then
                Error('');

        DeleteStatusDialog.Open(StrSubstNo(DeletingLinesLbl, Origin));

        XliffAllTranslation.SetRange(Origin, Origin);
        if XliffAllTranslation.FindSet() then
            XliffAllTranslation.DeleteAll(true);

        XliffUniqueTranslation.SetRange(Origin, Origin);
        if XliffUniqueTranslation.FindSet() then
            XliffUniqueTranslation.DeleteAll(true);

        DeleteStatusDialog.Close();
    end;

    procedure CheckAndDeleteSource(Origin: Text[100])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        ConfirmManagement: Codeunit "Confirm Management";
        StatusDialog: Dialog;
        DeleteSourceTxt: Label 'Bluace Source already exists. Do you want to delete the existing lines?';
        DeletingLinesTxt: Label 'Deleting Bluace Source. One moment please.';
    begin
        XliffAllTranslation.SetRange(Origin, Origin);
        if XliffAllTranslation.FindSet() then
            if ConfirmManagement.GetResponse(DeleteSourceTxt, true) then begin
                StatusDialog.Open(DeletingLinesTxt);

                XliffAllTranslation.DeleteAll(false);

                XliffUniqueTranslation.SetFilter(Origin, '%1|%2', Origin, XliffOrigin.BouwVision());
                if XliffUniqueTranslation.FindSet() then
                    XliffUniqueTranslation.DeleteAll(true);

                StatusDialog.Close();
            end;
    end;
}
