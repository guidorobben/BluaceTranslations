codeunit 83751 "Xliff All Translation Hlp TLS"
{
    Permissions =
        tabledata "Xliff All Translation TLS" = RM,
        tabledata "Xliff Error Log TLS" = RD,
        tabledata "Xliff Origin TLS" = R,
        tabledata "Xliff Unique Translation TLS" = RIMD;

    var
        XliffImportManager: Codeunit "Xliff Import Manager TLS";
        // CryptographyManagement: Codeunit "Cryptography Management";
        // OriginExists: Boolean;
        ImportXliffLbl: Label 'Translation #1##################### @2@@@@@@@@@@', Comment = '%1=Progress, %2=Count';
        CurrentClientFilename: Text;
    // XliffOrigin: Record "Xliff Origin TLS";

    procedure CleanupBluaceSource()
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslations, XliffUniqueTranslations2 : Record "Xliff Unique Translation TLS";
        DialogManagement: Codeunit "Dialog Management TLS";
        CheckBLCSourceTxt: Label 'Check Bluace Source @1@@@@@@@@@@';
        CleanupUpMsg: Label 'Cleaned Up';
    begin
        // When BVSourcelines are removed from UniqueTranslations, the need to be removed from the AllTranslations table
        //controleer of BV source gelijk is aan 
        XliffUniqueTranslations.SetFilter(Origin, '%1|%2', XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        XliffUniqueTranslations.SetRange(Priority, 1);
        //UniqueTranslations.SETRANGE("Prio Count",2);
        DialogManagement.OpenStatusWindow(CheckBLCSourceTxt, XliffUniqueTranslations.Count());
        if XliffUniqueTranslations.FindSet() then
            repeat
                if XliffUniqueTranslations2.Get(XliffOrigin.BaseApplicaton(), XliffUniqueTranslations.HashCode) then begin
                    //Base record gevonden. Als ze hetzelfde zijn, BV Source verwijderen
                    if (XliffUniqueTranslations."Caption ENU" = XliffUniqueTranslations2."Caption ENU") and
                       (XliffUniqueTranslations."Caption NLD" = XliffUniqueTranslations2."Caption NLD") and
                       (XliffUniqueTranslations."Caption DEU" = XliffUniqueTranslations2."Caption DEU") then
                        //Beide captions gelijk. Record is overbodig
                        //IF CONFIRM(FORMAT(UniqueTranslations)) = FALSE THEN 
                        //  ERROR(UniqueTranslations."Caption ENU");
                        XliffUniqueTranslations.Delete(false);
                    Commit(); //Save progress
                end;
                DialogManagement.UpdateStatusWindow();
            until XliffUniqueTranslations.Next() = 0;

        DialogManagement.CloseStatusWindow();

        Message(CleanupUpMsg)
    end;



    procedure DeleteSource(var XliffUniqueTranslations: Record "Xliff Unique Translation TLS")
    var
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        if XliffUniqueTranslations.Get(XliffOrigin.BouwVision(), XliffUniqueTranslations.HashCode) then
            XliffUniqueTranslations.Delete(true);

        if XliffUniqueTranslations.Get(XliffOrigin.Bluace(), XliffUniqueTranslations.HashCode) then
            XliffUniqueTranslations.Delete(true);
    end;

    procedure RightStr(String: Text; Length: Integer) Result: Text
    begin
        if String = '' then
            exit;

        if Length > StrLen(String) then
            exit(String);

        exit(CopyStr(String, StrLen(String) - Length + 1, Length));
    end;

    procedure ImportXliffFile(var XliffAllTranslation: Record "Xliff All Translation TLS")
    var
        XliffImportXliffFromTLS: Report "Xliff Import Xliff From TLS";
        Origin: Text[100];
    begin
        XliffImportXliffFromTLS.RunModal();
        Origin := XliffImportXliffFromTLS.GetOrigin();
        CurrentClientFilename := XliffImportXliffFromTLS.GetClientFilename();
        XliffImportManager.SetCurrentClientFilename(CurrentClientFilename);
        XliffImportManager.SetCurrentOrigin(Origin);

        if Origin <> '' then
            XliffAllTranslation.SetRange(Origin, Origin);

        XliffAllTranslation.SetRange(Issues);
        XliffAllTranslation.SetRange("Ignore Issues");
    end;

    procedure ExportXliffFile(var XliffAllTranslations: Record "Xliff All Translation TLS")
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffExportToXliffTLS: Report "Xliff Export To Xliff TLS";
        FileName: Text;
    begin
        XliffExportToXliffTLS.SetOrigin(XliffImportManager.GetCurrentOrigin());
        FileName := XliffImportManager.GetCurrentClientFilename();
        FileName := XliffOrigin.ConvertToG(FileName);
        XliffExportToXliffTLS.SetFileName(FileName);
        XliffExportToXliffTLS.Run();
    end;

    procedure CopyUnique(var XliffAllTranslation: Record "Xliff All Translation TLS")
    var
        XliffCopyUniqueTLS: Report "Xliff Copy Unique TLS";
        Org: Text;
    begin
        Org := XliffAllTranslation.GetFilter(Origin);
        if Org <> '' then begin
            XliffCopyUniqueTLS.SetOrigin(Org);
            XliffCopyUniqueTLS.UseRequestPage := false;
            XliffCopyUniqueTLS.Run();
        end;
    end;

    procedure CopyUniqueValues(Origin: Text[100])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        XliffUniqueTranslations: Page "Xliff Unique Translations TLS";
        StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
    begin
        if Origin = '' then
            exit;

        // Copy unique keys from AllTranslations to UniqueTranslations.
        XliffOrigin.Get(Origin);

        StatusDialog.Open(ImportXliffLbl);
        Counter := 0;

        XliffAllTranslation.SetFilter(HashCode, '<>%1', '');
        if Origin <> '' then
            XliffAllTranslation.SetFilter(Origin, Origin);

        if XliffOrigin.IsSourceOrigin(Origin) then begin
            XliffAllTranslation.SetFilter("Caption ENU", '<>%1', '');
            XliffAllTranslation.SetFilter("Caption NLD", '<>%1', '');
        end;

        if XliffAllTranslation.FindSet() then begin
            CounterTotal := XliffAllTranslation.Count();

            repeat
                Counter += 1;
                if Counter mod 43 = 0 then begin
                    StatusDialog.Update(1, Format(Counter) + '/' + Format(CounterTotal));
                    StatusDialog.Update(2, Round(Counter * (9999 / CounterTotal), 1, '='));
                end;

                XliffUniqueTranslation.SetRange(Origin, XliffAllTranslation.Origin);
                XliffUniqueTranslation.SetRange(HashCode, XliffAllTranslation.HashCode);

                if not (XliffUniqueTranslation.FindFirst()) then begin
                    XliffUniqueTranslation.Reset();
                    XliffUniqueTranslation.Init();

                    XliffOrigin.SetRange(Origin, XliffAllTranslation.Origin);
                    if XliffOrigin.FindFirst() then
                        XliffUniqueTranslation.Priority := XliffOrigin.Priority
                    else
                        XliffUniqueTranslation.Priority := 100;

                    XliffUniqueTranslation.Origin := XliffAllTranslation.Origin;
                    XliffUniqueTranslation.HashCode := XliffAllTranslation.HashCode;
                    XliffUniqueTranslation.Key := XliffAllTranslation.Key;
                    XliffUniqueTranslation.Validate("Caption ENU", XliffAllTranslation."Caption ENU");
                    XliffUniqueTranslation.Validate("Caption NLD", XliffAllTranslation."Caption NLD");

                    if XliffOrigin."Process DEU" then
                        XliffUniqueTranslation.Validate("Caption DEU", XliffAllTranslation."Caption DEU");

                    XliffUniqueTranslation.Insert(false);
                end else
                    //Record al aanwezig
                    if Origin in [XliffOrigin.Bluace(), XliffOrigin.BouwVision()] then begin
                        if XliffUniqueTranslation."Caption ENU" = '' then
                            XliffUniqueTranslation.Validate("Caption ENU", XliffAllTranslation."Caption ENU");

                        if XliffUniqueTranslation."Caption NLD" = '' then
                            XliffUniqueTranslation.Validate("Caption NLD", XliffAllTranslation."Caption NLD");

                        if XliffOrigin."Process DEU" then
                            if XliffUniqueTranslation."Caption DEU" = '' then
                                XliffUniqueTranslation.Validate("Caption DEU", XliffAllTranslation."Caption DEU");

                        XliffUniqueTranslation.Modify(false);
                    end;
            until XliffAllTranslation.Next() = 0;

        end;

        StatusDialog.Close();

        XliffUniqueTranslation.Reset();
        XliffUniqueTranslation.SetRange(Origin, Origin);
        XliffUniqueTranslations.SetTableView(XliffUniqueTranslation);
        XliffUniqueTranslations.Run();
    end;

    procedure ReplaceStr(var String: Text[250]; ltWhat: Text[100]; ltWith: Text[100]; lbOnce: Boolean) Result: Boolean
    var
        liPos: Integer;
        TempString: Text[250];
    begin
        TempString := String;

        if lbOnce then begin
            liPos := StrPos(TempString, ltWhat);
            if liPos > 0 then begin
                TempString := CopyStr(TempString, 1, liPos - 1) +
                                ltWith +
                                CopyStr(TempString, liPos + StrLen(ltWhat));

                Result := true;
            end;
        end else
            while StrPos(TempString, ltWhat) > 0 do begin
                liPos := StrPos(TempString, ltWhat);
                TempString := CopyStr(TempString, 1, liPos - 1) +
                                ltWith +
                                CopyStr(TempString, liPos + StrLen(ltWhat));

                Result := true;
            end;

        String := TempString;
    end;

    procedure ModifyCaptions(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS"; XliffLanguage: Enum "Xliff Language TLS"; Origin: Text[100])
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation1, XliffUniqueTranslation2, XliffUniqueTranslation3 : Record "Xliff Unique Translation TLS";
        StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
        AddTranslationsTxt: Label 'Check #2 Captions @1@@@@@@@@@@', Comment = '%1=Count, %2=Count2';
    begin
        // Fill missing ENU-/NLD-Captions
        StatusDialog.Open(AddTranslationsTxt);
        StatusDialog.Update(2, Format(XliffLanguage));
        Counter := 0;

        // UniqueTranslations_lrec = All Unique Translations from BouwVision Apps.
        // UniqueTranslations2_lrec = All Unique Translations from Base/System/BV Source, with Caption
        // UniqueTranslations3_lrec = Copy of UniqueTranslations_lrec, Changes are made here.

        //UniqueTranslations.SETFILTER("Caption NLD", '%1', '');
        XliffUniqueTranslation1.FilterGroup(2);
        XliffUniqueTranslation1.SetFilter(Origin, '<>%1 & <>%2 & <>%3 & <>%4', XliffOrigin.BaseApplicaton(), XliffOrigin.SystemApplication(), XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        XliffUniqueTranslation1.FilterGroup(0);

        if Origin <> '' then
            XliffUniqueTranslation1.SetRange(Origin, Origin);

        XliffUniqueTranslation1.CopyFilters(XliffUniqueTranslation); //kopie van schemerm?

        if XliffUniqueTranslation1.FindSet() then begin
            CounterTotal := XliffUniqueTranslation1.Count();

            repeat
                Counter += 1;
                if (Counter mod 23) = 0 then
                    StatusDialog.Update(1, Round(Counter * (9999 / CounterTotal), 1, '='));

                XliffUniqueTranslation2.SetCurrentKey(HashCode, Priority);
                case XliffLanguage of
                    XliffLanguage::ENU:
                        XliffUniqueTranslation2.SetFilter("Caption ENU", '<>%1', '');
                    XliffLanguage::NLD:
                        XliffUniqueTranslation2.SetFilter("Caption NLD", '<>%1', '');
                    XliffLanguage::DEU:
                        XliffUniqueTranslation2.SetFilter("Caption DEU", '<>%1', '');
                end;
                XliffUniqueTranslation2.SetRange(HashCode, XliffUniqueTranslation1.HashCode);
                XliffUniqueTranslation2.SetRange(Priority, 1, 99);

                if XliffUniqueTranslation2.FindFirst() then begin
                    XliffUniqueTranslation3.Copy(XliffUniqueTranslation1);
                    case XliffLanguage of
                        XliffLanguage::ENU:
                            begin
                                XliffUniqueTranslation3."Caption ENU" := XliffUniqueTranslation2."Caption ENU";
                                XliffUniqueTranslation3."Caption ENU Modified" := true;
                            end;
                        XliffLanguage::NLD:
                            begin
                                XliffUniqueTranslation3."Caption NLD" := XliffUniqueTranslation2."Caption NLD";
                                XliffUniqueTranslation3."Caption NLD Modified" := true;
                            end;
                        XliffLanguage::DEU:
                            begin
                                XliffUniqueTranslation3."Caption DEU" := XliffUniqueTranslation2."Caption DEU";
                                XliffUniqueTranslation3."Caption DEU Modified" := true;
                            end;
                    end;

                    XliffUniqueTranslation3.Modify(false);
                end;
            until XliffUniqueTranslation1.Next() = 0;

            StatusDialog.Close();

            Commit(); //Save Progress
            ValidateValues(Origin);

        end;
    end;

    procedure ValidateValues(Origin: Text[100])
    // Check captions:
    // - Captions are filled.  -->
    // - NLD Captions equal to key.  --> Needs attention

    //dlgStatus.OPEN(CheckTranslations);
    var
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
    // Counter: Integer;
    // CounterTotal: Integer;
    begin
        // Counter := 0;

        if Origin <> '' then
            XliffUniqueTranslation.SetRange(Origin, Origin);

        if XliffUniqueTranslation.FindSet() then
            // CounterTotal := UniqueTranslations.Count;

            repeat
                //intTeller += 1;
                //dlgStatus.UPDATE(1, ROUND(intTeller * (9999 / intTotaal),1,'='));

                if XliffUniqueTranslation."Caption ENU" <> '' then
                    XliffUniqueTranslation."Caption ENU Ok" := true
                else
                    XliffUniqueTranslation."Caption ENU Ok" := false;

                if XliffUniqueTranslation."Caption NLD" <> '' then
                    XliffUniqueTranslation."Caption NLD Ok" := true
                else
                    XliffUniqueTranslation."Caption NLD Ok" := false;

                if XliffUniqueTranslation."Caption DEU" <> '' then
                    XliffUniqueTranslation."Caption DEU Ok" := true
                else
                    XliffUniqueTranslation."Caption DEU Ok" := false;

                if XliffUniqueTranslation.Key = XliffUniqueTranslation."Caption NLD" then
                    XliffUniqueTranslation."Equal Captions" := true;

                XliffUniqueTranslation.Modify(false);

            until XliffUniqueTranslation.Next() = 0;
    end;

    procedure ProcessChanges(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS")
    var
        XliffOrigin: Record "Xliff Origin TLS";
        Language: Enum "Xliff Language TLS";
        Origin: Text;
    begin
        Origin := XliffUniqueTranslation.GetFilter(Origin);
        XliffOrigin.Get(CopyStr(Origin, 1, 20));

        ModifyCaptions(XliffUniqueTranslation, Language::ENU, XliffOrigin.Origin);
        ModifyCaptions(XliffUniqueTranslation, Language::NLD, XliffOrigin.Origin);

        if XliffOrigin."Process DEU" then
            ModifyCaptions(XliffUniqueTranslation, Language::DEU, XliffOrigin.Origin);
    end;

    procedure ProcessChanges(var XliffUniqueTranslation: Record "Xliff Unique Translation TLS"; Language: Enum "Xliff Language TLS"; Origin: Text[100])
    // Copy the modified NLD captions back to the AllTranslations
    var
        XliffOrigin: Record "Xliff Origin TLS";
        // XliffAllTranslations: Record "Xliff All Translations TLS";
        XliffUniqueTranslation1, XliffUniqueTranslation2, XliffUniqueTranslation3 : Record "Xliff Unique Translation TLS";
        StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
        ProcessChangesLbl: Label 'Translation #1#################### @2@@@@@@@@@@', Comment = '%1=Progress, %2=Count';
    begin
        StatusDialog.Open(ProcessChangesLbl);
        StatusDialog.Update(2, Format(Language));
        Counter := 0;

        XliffUniqueTranslation1.FilterGroup(2);
        XliffUniqueTranslation1.SetFilter(Origin, '<>%1&<>%2&<>%3&<>%4', XliffOrigin.BaseApplicaton(), XliffOrigin.SystemApplication(), XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        XliffUniqueTranslation1.FilterGroup(0);

        if Origin <> '' then
            XliffUniqueTranslation1.SetRange(Origin, Origin);

        XliffUniqueTranslation1.CopyFilters(XliffUniqueTranslation); //kopie van schemerm?
        XliffUniqueTranslation1.SetRange("Skip in Export", false);
        //UniqueTranslations.SETRANGE("Caption NLD Modified", TRUE);

        if XliffUniqueTranslation1.FindSet() then begin
            CounterTotal := XliffUniqueTranslation1.Count();

            repeat
                Counter += 1;
                StatusDialog.Update(1, Format(Counter) + '/' + Format(CounterTotal));
                StatusDialog.Update(2, Round(Counter * (9999 / CounterTotal), 1, '='));

                XliffUniqueTranslation2.SetCurrentKey(HashCode, Priority);
                case Language of
                    Language::ENU:
                        XliffUniqueTranslation2.SetFilter("Caption ENU", '<>%1', '');
                    Language::NLD:
                        XliffUniqueTranslation2.SetFilter("Caption NLD", '<>%1', '');
                    Language::DEU:
                        XliffUniqueTranslation2.SetFilter("Caption DEU", '<>%1', '');
                end;
                XliffUniqueTranslation2.SetRange(HashCode, XliffUniqueTranslation1.HashCode);
                XliffUniqueTranslation2.SetRange(Priority, 1, 99);

                if XliffUniqueTranslation2.FindFirst() then begin
                    XliffUniqueTranslation3.Copy(XliffUniqueTranslation1);
                    case Language of
                        Language::ENU:
                            begin
                                XliffUniqueTranslation3."Caption ENU" := XliffUniqueTranslation2."Caption ENU";
                                XliffUniqueTranslation3."Caption ENU Modified" := true;
                            end;
                        Language::NLD:
                            begin
                                XliffUniqueTranslation3."Caption NLD" := XliffUniqueTranslation2."Caption NLD";
                                XliffUniqueTranslation3."Caption NLD Modified" := true;
                            end;
                        Language::DEU:
                            begin
                                XliffUniqueTranslation3."Caption DEU" := XliffUniqueTranslation2."Caption DEU";
                                XliffUniqueTranslation3."Caption DEU Modified" := true;
                            end;
                    end;
                    XliffUniqueTranslation3.Modify(false);
                end;
                XliffUniqueTranslation1.Issues := 0;
            until XliffUniqueTranslation1.Next() = 0;

        end;

        StatusDialog.Close();
    end;

    // local procedure GetNextLineNo(Origin_ptxt: Text[100]): Integer
    // var
    //     XliffAllTranslations: Record "Xliff All Translation TLS";
    // begin
    //     XliffAllTranslation.SetRange(Origin, Origin_ptxt);
    //     if XliffAllTranslation.FindLast() then
    //         exit(XliffAllTranslation."Line No.")
    //     else
    //         exit(0);
    // end;

    procedure CopyUniqueValues(var XliffAllTranslation: Record "Xliff All Translation TLS")
    var
        XliffCopyUniqueTLS: Report "Xliff Copy Unique TLS";
        Orgin: Text;
    begin
        Orgin := XliffImportManager.GetCurrentOrigin();
        if Orgin <> '' then begin
            XliffCopyUniqueTLS.SetOrigin(Orgin);
            XliffCopyUniqueTLS.UseRequestPage := false;
            XliffCopyUniqueTLS.Run();
        end;

        OpenUniqueTranslations(Orgin);
    end;

    procedure OpenUniqueTranslations(Origin: Text)
    var
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
        XliffUniqueTranslations: Page "Xliff Unique Translations TLS";
    begin
        XliffUniqueTranslation.Reset();
        XliffUniqueTranslation.SetRange(Origin, Origin);

        XliffUniqueTranslations.SetTableView(XliffUniqueTranslation);
        XliffUniqueTranslations.Run();
    end;

    procedure ReloadXliffFile(CurrentClientFilename2: Text)
    var
        XMLFileInStream: InStream;
        ServerFileName: Text;
    begin
        if CurrentClientFilename2 = '' then
            exit;

        // ServerFileName := FileManagement.UploadFileSilent(CurrentClientFilename2); //TODO Fix
        ImportFromXLiff(XMLFileInStream, ServerFileName, CurrentClientFilename2, true);
    end;

    procedure ImportFromXLiff(XMLFileInStream: InStream; XMLFileName: Text; ClientFileName: Text; SkipAskForDelete: Boolean) Origin: Text[100]
    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        XliffImportXliffMeth: Codeunit "Xliff Import Xliff Meth. TLS";
        IsGFile: Boolean;
        // XMLFileInStream: InStream;
        Lang: Text;
    begin
        Lang := BluaceFunctions.RightStr(ClientFileName, 6);
        Lang := UpperCase(Lang);
        if Lang = '.G.XLF' then
            IsGFile := true;

        exit(XliffImportXliffMeth.ImportFromXLiff(XMLFileName, XMLFileInStream, IsGFile, SkipAskForDelete));
    end;

    procedure ValidateAllValues(Origin: Text[100])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffErrorLog: Record "Xliff Error Log TLS";
        // intTeller: Integer;
        // intTotal: Integer;
        IssueCount: Integer;
    begin
        // Check captions:
        // - Captions are filled.  -->
        // - NLD Captions equal to key.  --> Needs attention

        //dlgStatus.OPEN(CheckTranslations);
        // intTeller := 0;

        XliffErrorLog.DeleteAll(false);
        Commit(); //Save progress

        if Origin <> '' then
            XliffAllTranslation.SetRange(Origin, Origin);

        if XliffAllTranslation.FindSet(true) then //begin
            // intTotal := XliffAllTranslation.Count;

            repeat
                IssueCount := 0;

                if IsNullGuid(XliffAllTranslation."Source System Id") then begin
                    XliffAllTranslation."Source System Id" := CreateGuid();
                    XliffAllTranslation.Modify(false);
                end;

                CheckToolTip(XliffAllTranslation, IssueCount);
                CheckLabel(XliffAllTranslation, IssueCount);
                CheckOther(XliffAllTranslation, IssueCount);

                if IssueCount <> XliffAllTranslation.Issues then begin
                    XliffAllTranslation.Issues := IssueCount;
                    XliffAllTranslation.Modify(false);
                end;
            until XliffAllTranslation.Next() = 0;
        // end;
    end;

    local procedure CheckToolTip(var XliffAllTranslation: Record "Xliff All Translation TLS"; var IssueCount: Integer)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
        BluaceFunctions: Codeunit "Bluace Functions TLS";
    begin
        if XliffAllTranslation.IsTooltip() then begin
            if not (BluaceFunctions.RightStr(XliffAllTranslation.Key, 1) in ['.', '!']) then begin
                XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'ToolTip (Key) should end with a ''.!?''.');
                IssueCount += 1;
            end;

            if XliffAllTranslation."Caption ENU" <> '' then
                if not (BluaceFunctions.RightStr(XliffAllTranslation."Caption ENU", 1) in ['.', '!']) then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'ToolTip Err (ENU) should end with a ''.!?''.');
                    IssueCount += 1;
                end;

            if XliffAllTranslation."Caption NLD" <> '' then
                if not (BluaceFunctions.RightStr(XliffAllTranslation."Caption NLD", 1) in ['.', '!']) then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'ToolTip Err (NLD) should end with a ''.!?''.');
                    IssueCount += 1;
                end;
        end;
    end;

    local procedure CheckLabel(var XliffAllTranslation: Record "Xliff All Translation TLS"; var IssueCount: Integer)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
        BluaceFunctions: Codeunit "Bluace Functions TLS";
    begin
        if XliffAllTranslation.IsLabel() then begin
            if XliffAllTranslation.IsLabelErr() then
                if not (BluaceFunctions.RightStr(XliffAllTranslation.Key, 1) in ['.', '!', '?']) then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'Label Err (Key) should end with a ''.!?''.');
                    IssueCount += 1;
                end;

            if XliffAllTranslation."Caption ENU" <> '' then
                if not (BluaceFunctions.RightStr(XliffAllTranslation."Caption ENU", 1) in ['.', '!', '?']) then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'Label Err (ENU) should end with a ''.!?''.');
                    IssueCount += 1;
                end;

            if XliffAllTranslation."Caption NLD" <> '' then
                if not (BluaceFunctions.RightStr(XliffAllTranslation."Caption NLD", 1) in ['.', '!', '?']) then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'Label Err (NLD) should end with a ''.!?''.');
                    IssueCount += 1;
                end;
        end;
    end;

    local procedure CheckOther(var XliffAllTranslation: Record "Xliff All Translation TLS"; var IssueCount: Integer)
    var
        XliffErrorLog: Record "Xliff Error Log TLS";
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        Pos: Integer;
    begin
        if XliffAllTranslation."Caption NLD" <> '' then begin
            if CopyStr(XliffAllTranslation."Caption NLD", 1, 1) = ' ' then
                if CopyStr(XliffAllTranslation."Caption NLD", 1, 2) <> ' ,' then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'NLD starts with a space.');
                    IssueCount += 1;
                end;

            if BluaceFunctions.RightStr(XliffAllTranslation."Caption ENU", 1) = '.' then
                if BluaceFunctions.RightStr(XliffAllTranslation."Caption NLD", 1) <> '.' then begin
                    XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'ENU ends with a ''.'' but not NLD.');
                    IssueCount += 1;
                end;
        end;

        //Key
        if BluaceFunctions.RightStr(XliffAllTranslation.Key, 1) = ' ' then begin
            XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'KEY ends with a space.');
            IssueCount += 1;
        end;

        Pos := StrPos(XliffAllTranslation.Key, '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'Key has two spaces.');
            IssueCount += 1;
        end;

        Pos := StrPos(XliffAllTranslation."Caption ENU", '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'ENU has two spaces.');
            IssueCount += 1;
        end;

        Pos := StrPos(XliffAllTranslation."Caption NLD", '  ');
        if Pos <> 0 then begin
            XliffErrorLog.AddError(XliffAllTranslation."Source System Id", 'NLD has two spaces.');
            IssueCount += 1;
        end;
    end;
}
