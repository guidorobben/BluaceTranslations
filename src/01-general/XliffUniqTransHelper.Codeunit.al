codeunit 83755 "Xliff Uniq. Trans. Helper TLS"
{
    Permissions =
        tabledata "Xliff All Translation TLS" = RIM,
        tabledata "Xliff Error Log TLS" = R,
        tabledata "Xliff Origin TLS" = R,
        tabledata "Xliff Unique Translation TLS" = RIM;

    var
    // ImportXliffLbl: Label 'Translation #1##################### @2@@@@@@@@@@', Comment = '%1=Progress, %2=Count';

    // procedure ProcessChanges(Origin: Text)
    // var
    //     RealOrigin: Text[100];
    // begin
    //     RealOrigin := CopyStr(Origin, 1, 100);
    //     ProcessChanges(RealOrigin);
    // end;

    procedure ProcessChanges(Origin: Text[100])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        StatusDialog: Dialog;
        intTeller, intTotaal : Integer;
        ProcessChangesTxt: Label 'Translation #1#################### @2@@@@@@@@@@', Comment = '%1=Counter, %2=Total Counter';
    begin
        // Copy the modified NLD captions back to the AllTranslations

        StatusDialog.Open(ProcessChangesTxt);
        intTeller := 0;

        if Origin <> '' then
            XliffUniqueTranslation.SetRange(Origin, Origin);

        XliffUniqueTranslation.SetRange("Skip in Export", false);

        if XliffUniqueTranslation.FindSet() then begin
            intTotaal := XliffUniqueTranslation.Count();

            repeat
                intTeller += 1;
                StatusDialog.Update(1, Format(intTeller) + '/' + Format(intTotaal));
                StatusDialog.Update(2, Round(intTeller * (9999 / intTotaal), 1, '='));

                if (XliffUniqueTranslation."Caption ENU" <> '') or (XliffUniqueTranslation."Caption NLD" <> '') or (XliffUniqueTranslation."Caption DEU" <> '') then begin
                    //AllTranslations.SETRANGE(origin, UniqueTranslations.Origin);
                    XliffAllTranslation.SetFilter(Origin, '<>%1 & <>%2 & <>%3', XliffOrigin.BaseApplicaton(), XliffOrigin.SystemApplication(), XliffOrigin.Bluace());
                    XliffAllTranslation.SetRange(HashCode, XliffUniqueTranslation.HashCode);

                    if XliffAllTranslation.FindSet() then begin
                        if XliffUniqueTranslation."Caption ENU" <> '' then
                            XliffAllTranslation.ModifyAll("Caption ENU", XliffUniqueTranslation."Caption ENU", true);

                        if XliffUniqueTranslation."Caption NLD" <> '' then
                            XliffAllTranslation.ModifyAll("Caption NLD", XliffUniqueTranslation."Caption NLD", true);

                        if XliffUniqueTranslation."Caption DEU" <> '' then
                            XliffAllTranslation.ModifyAll("Caption DEU", XliffUniqueTranslation."Caption DEU", true);
                    end;
                end;

            until XliffUniqueTranslation.Next() = 0;
        end;

        StatusDialog.Close();
    end;

    procedure ValidateCaptions(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS")
    begin
        // Indicate if a caption for a specific language is filled.
        XliffUniqueTranslation."Caption ENU Ok" := (XliffUniqueTranslation."Caption ENU" <> '');
        XliffUniqueTranslation."Caption NLD Ok" := (XliffUniqueTranslation."Caption NLD" <> '');
        XliffUniqueTranslation."Equal Captions" := (XliffUniqueTranslation.Key = XliffUniqueTranslation."Caption NLD");

        XliffUniqueTranslation."Double Caption" := CheckDoubleCaptions(XliffUniqueTranslation);
    end;

    procedure CheckDoubleCaptions(var Rec: Record "Xliff Unique Translation TLS"): Boolean
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
    begin
        if (Rec.IsBusinessCentral() or Rec.IsBluace()) then begin
            XliffUniqueTranslation.SetRange(HashCode, Rec.HashCode);
            if Rec.IsBluace() then
                XliffUniqueTranslation.SetFilter(Origin, '%1|%2', XliffOrigin.BaseApplicaton(), 'System Application');
            if Rec.IsBusinessCentral() then
                XliffUniqueTranslation.SetFilter(Origin, '%1|%2', 'BouwVision', 'Bluace');
            // if XliffUniqueTranslation.FindFirst() then
            if not XliffUniqueTranslation.IsEmpty() then
                exit(true);

            exit(false);

        end else
            exit(false);
    end;

    procedure ValidateUniqueValues(Origin: Text[100])
    var
        // AllTranslations: Record "Xliff All Translations TLS";
        XliffUniqueTranslations: Record "Xliff Unique Translation TLS";
        // intTeller, 
        // intTotaal: Integer;
        IssueCount: Integer;
    begin
        // Check captions:
        // - Captions are filled.  -->
        // - NLD Captions equal to key.  --> Needs attention

        //dlgStatus.OPEN(CheckTranslations);
        // intTeller := 0;

        if Origin <> '' then
            XliffUniqueTranslations.SetRange(Origin, Origin);

        if XliffUniqueTranslations.FindSet() then
            // intTotaal := UniqueTranslations.Count;

            repeat
                IssueCount := 0;

                CheckLanguageCaptions(XliffUniqueTranslations);
                // if XliffUniqueTranslations."Caption ENU" <> '' then
                //     XliffUniqueTranslations."Caption ENU Ok" := true
                // else
                //     XliffUniqueTranslations."Caption ENU Ok" := false;

                // if XliffUniqueTranslations."Caption NLD" <> '' then
                //     XliffUniqueTranslations."Caption NLD Ok" := true
                // else
                //     XliffUniqueTranslations."Caption NLD Ok" := false;

                // if XliffUniqueTranslations."Caption DEU" <> '' then
                //     XliffUniqueTranslations."Caption DEU Ok" := true
                // else
                //     XliffUniqueTranslations."Caption DEU Ok" := false;

                // if XliffUniqueTranslations.Key = XliffUniqueTranslations."Caption NLD" then
                //     XliffUniqueTranslations."Equal Captions" := true;

                CheckUniqueOther(XliffUniqueTranslations, IssueCount);

                if IssueCount <> XliffUniqueTranslations.Issues then
                    XliffUniqueTranslations.Issues := IssueCount;

                XliffUniqueTranslations.Modify(false);
            until XliffUniqueTranslations.Next() = 0;
        //dlgStatus.CLOSE;
    end;

    local procedure CheckLanguageCaptions(var XliffUniqueTranslations: Record "Xliff Unique Translation TLS")
    begin
        if XliffUniqueTranslations."Caption ENU" <> '' then
            XliffUniqueTranslations."Caption ENU Ok" := true
        else
            XliffUniqueTranslations."Caption ENU Ok" := false;

        if XliffUniqueTranslations."Caption NLD" <> '' then
            XliffUniqueTranslations."Caption NLD Ok" := true
        else
            XliffUniqueTranslations."Caption NLD Ok" := false;

        if XliffUniqueTranslations."Caption DEU" <> '' then
            XliffUniqueTranslations."Caption DEU Ok" := true
        else
            XliffUniqueTranslations."Caption DEU Ok" := false;

        if XliffUniqueTranslations.Key = XliffUniqueTranslations."Caption NLD" then
            XliffUniqueTranslations."Equal Captions" := true;
    end;


    local procedure CheckUniqueOther(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS"; var IssueCount: Integer)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        Pos: Integer;
    begin
        XliffErrorLog.ClearErrors(XliffUniqueTranslation."Source System Id");

        if XliffUniqueTranslation."Caption NLD" <> '' then begin
            if CopyStr(XliffUniqueTranslation."Caption NLD", 1, 1) = ' ' then
                if CopyStr(XliffUniqueTranslation."Caption NLD", 1, 2) <> ' ,' then begin
                    XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'NLD starts with a space.');
                    IssueCount += 1;
                end;

            if BluaceFunctions.RightStr(XliffUniqueTranslation."Caption ENU", 1) = '.' then
                if BluaceFunctions.RightStr(XliffUniqueTranslation."Caption NLD", 1) <> '.' then begin
                    XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'ENU ends with a ''.'' but not NLD.');
                    IssueCount += 1;
                end;
        end;

        //Key
        if BluaceFunctions.RightStr(XliffUniqueTranslation.Key, 1) = ' ' then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'KEY ends with a space.');
            IssueCount += 1;
        end;


        Pos := StrPos(XliffUniqueTranslation.Key, '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'Key has two spaces.');
            IssueCount += 1;
        end;

        Pos := StrPos(XliffUniqueTranslation."Caption ENU", '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'ENU has two spaces.');
            IssueCount += 1;
        end;

        Pos := StrPos(XliffUniqueTranslation."Caption NLD", '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'NLD has two spaces.');
            IssueCount += 1;
        end;

        CheckForWords(XliffUniqueTranslation, IssueCount);
    end;

    local procedure CheckForWords(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS"; var IssueCount: Integer)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
        Index: Integer;
        SearchText: Text[30];
    begin
        //PTE
        SearchText := 'PTE';

        Index := StrPos(XliffUniqueTranslation.Key, SearchText);
        if Index <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'Key has text: PTE.');
            IssueCount += 1;
        end;

        Index := StrPos(XliffUniqueTranslation."Caption ENU", SearchText);
        if Index <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'ENU has text: PTE.');
            IssueCount += 1;
        end;

        Index := StrPos(XliffUniqueTranslation."Caption NLD", SearchText);
        if Index <> 0 then begin
            XliffErrorLog.AddError(XliffUniqueTranslation."Source System Id", 'NLD has text: PTE.');
            IssueCount += 1;
        end;
    end;

    procedure SameCaptionNLD(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS")
    var
        XliffUniqueTranslation2: Record "Xliff Unique Translation TLS";
    begin
        XliffUniqueTranslation2.CopyFilters(XliffUniqueTranslation);
        XliffUniqueTranslation2.ModifyAll("Equal Captions", false, true);
        if XliffUniqueTranslation2.FindSet(true) then
            repeat
                if XliffUniqueTranslation2."Caption NLD" = XliffUniqueTranslation2."Caption ENU" then begin
                    XliffUniqueTranslation2."Equal Captions" := true;
                    XliffUniqueTranslation2.Modify(false);
                end;
            until XliffUniqueTranslation2.Next() = 0;
    end;

    procedure SameCaptionDEU(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS")
    var
        XliffUniqueTranslation2: Record "Xliff Unique Translation TLS";
    begin
        XliffUniqueTranslation2.CopyFilters(XliffUniqueTranslation);
        XliffUniqueTranslation2.ModifyAll("Equal Captions", false, true);
        if XliffUniqueTranslation2.FindSet(true) then
            repeat
                if XliffUniqueTranslation2."Caption DEU" = XliffUniqueTranslation2."Caption ENU" then begin
                    XliffUniqueTranslation2."Equal Captions" := true;
                    XliffUniqueTranslation2.Modify(false);
                end;
            until XliffUniqueTranslation2.Next() = 0;
    end;

    procedure ReloadXliffFile(CurrentClientFilename: Text)
    var
        ServerFilename: Text;
    // FileManagement: Codeunit "File Management";
    begin
        if CurrentClientFilename = '' then
            exit;

        // ServerFilename := FileManagement.UploadFileSilent(CurrentClientFilename); //TODO Fix
        ImportFromXliff(ServerFilename, CurrentClientFilename, true);
    end;

    procedure CopyUniqueValues(Origin: Text[100])
    var
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
    begin
        XliffAllTranslationHlp.CopyUniqueValues(Origin);
    end;

    procedure ImportFromXliff(XMLFileName: Text; ClientFileName: Text; SkipAskForDelete: Boolean) Result: Text[250]
    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        XliffImportXliffMeth: Codeunit "Xliff Import Xliff Meth. TLS";
        IsGFile: Boolean;
        XMLFileInStream: InStream;
        Lang: Text;
    begin
        Lang := BluaceFunctions.RightStr(ClientFileName, 6);
        Lang := UpperCase(Lang);
        if Lang = '.G.XLF' then
            IsGFile := true;

        exit(XliffImportXliffMeth.ImportFromXLiff(XMLFileName, XMLFileInStream, IsGFile, SkipAskForDelete));
    end;

    procedure ExportDataToXliff(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS")
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffExportToXliffTLS: Report "Xliff Export To Xliff TLS";
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        XliffImportManager: Codeunit "Xliff Import Manager TLS";
        FileName: Text;
        CurrentOrigin: Text[100];
    begin
        CurrentOrigin := XliffImportManager.GetCurrentOrigin();
        if CurrentOrigin <> '' then begin
            XliffAllTranslationHlp.ProcessChanges(XliffUniqueTranslation);
            XliffExportToXliffTLS.SetOrigin(CurrentOrigin);
            Commit(); //Save progress
        end;
        FileName := XliffImportManager.GetCurrentClientFilename();
        FileName := XliffOrigin.ConvertToG(FileName);
        XliffExportToXliffTLS.SetFileName(FileName);
        XliffExportToXliffTLS.Run();
    end;

    procedure AddToSource(var XliffUniqueTranslations: Record "Xliff Unique Translation TLS")
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        LineNo: Integer;
    begin
        // Key from a BV app-file could be needed to be copied to the BVSource.
        XliffUniqueTranslation.SetFilter(Origin, '%1|%2', XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        XliffUniqueTranslation.SetRange(HashCode, XliffUniqueTranslations.HashCode);
        if XliffUniqueTranslation.FindFirst() then
            //ERROR(STRSUBSTNO(ErrSourceExists, UniqueTranslations_prec.Key));
            exit;

        Clear(XliffUniqueTranslation);
        XliffUniqueTranslation.Copy(XliffUniqueTranslations);
        XliffUniqueTranslation.Origin := XliffOrigin.Bluace();
        XliffUniqueTranslation.Priority := 1;
        XliffUniqueTranslation.Insert(false);

        Clear(XliffAllTranslation);
        XliffAllTranslation.SetRange(Origin, XliffOrigin.Bluace());
        if XliffAllTranslation.FindLast() then
            LineNo := XliffAllTranslation."Line No." + 1
        else
            LineNo := 1;

        XliffAllTranslation.Reset();
        XliffAllTranslation.Init();

        XliffAllTranslation.HashCode := XliffUniqueTranslations.HashCode;
        XliffAllTranslation."Line No." := LineNo;
        XliffAllTranslation.Key := XliffUniqueTranslations.Key;
        XliffAllTranslation."Caption ENU" := XliffUniqueTranslations."Caption ENU";
        XliffAllTranslation."Caption NLD" := XliffUniqueTranslations."Caption NLD";
        XliffAllTranslation."Caption DEU" := XliffUniqueTranslations."Caption DEU";
        XliffAllTranslation.Origin := XliffOrigin.Bluace();

        XliffAllTranslation.Insert(false);
    end;
}
