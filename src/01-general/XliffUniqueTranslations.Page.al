page 83754 "Xliff Unique Translations TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Unique Translations';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = Worksheet;
    Permissions =
        tabledata "Xliff Origin TLS" = R,
        tabledata "Xliff Unique Translation TLS" = RM;
    SourceTable = "Xliff Unique Translation TLS";
    SourceTableView = where(Origin = filter(<> 'System Application&<>BouwVision Source&<>Bluace Source'));
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin)
                {
                    Visible = false;
                }
                field("Key"; Rec."Key")
                {
                    Editable = false;
                }
                field("Caption ENU"; Rec."Caption ENU")
                {

                    // trigger OnValidate()
                    // begin
                    //     if Rec."Caption ENU" <> '' then
                    //         Rec."Caption ENU Modified" := true
                    //     else
                    //         Rec."Caption ENU Modified" := false;
                    // end;
                }
                field("Caption NLD"; Rec."Caption NLD")
                {

                    // trigger OnValidate()
                    // begin
                    //     IF rec."Caption NLD" <> '' THEN
                    //         rec."Caption NLD Modified" := TRUE
                    //     ELSE
                    //         rec."Caption NLD Modified" := FALSE;
                    // end;
                }
                field("Caption DEU"; Rec."Caption DEU")
                {
                    Visible = false;
                }
                field(Issues; Rec.Issues) { }
                field("Ignore Issues"; Rec."Ignore Issues") { }
                field("Caption ENU Ok"; Rec."Caption ENU Ok")
                {
                    Visible = false;
                }
                field("Caption NLD Ok"; Rec."Caption NLD Ok")
                {
                    Visible = false;
                }
                field("Caption DEU Ok"; Rec."Caption DEU Ok")
                {
                    Visible = false;
                }
                field("Caption ENU Modified"; Rec."Caption ENU Modified")
                {
                    Visible = false;
                }
                field("Caption NLD Modified"; Rec."Caption NLD Modified")
                {
                    Visible = false;
                }
                field("Caption DEU Modified"; Rec."Caption DEU Modified")
                {
                    Visible = false;
                }
                field("Equal Captions"; Rec."Equal Captions")
                {
                    Editable = false;
                    Visible = false;
                }
                field("Skip in Export"; Rec."Skip in Export")
                {
                    Visible = false;
                }
                field("Double Caption"; Rec."Double Caption") { }
                field("Prio Count"; Rec."Prio Count") { }
            }
            part("Xliff Unique Trans. Sub TLS"; "Xliff Unique Trans. Sub TLS")
            {
                Caption = 'Translations';
                SubPageLink = HashCode = field(HashCode);
                SubPageView = sorting(HashCode, Priority);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(Check)
            {
                Caption = 'Check';

                action(ShowMissingENUCaptions)
                {
                    Caption = 'Show Missing ENU Captions';
                    Image = Language;

                    trigger OnAction()
                    begin
                        Rec.SetRange("Caption ENU Ok", false);
                        Rec.SetRange("Caption NLD Ok");
                        Rec.SetRange("Caption DEU Ok");
                        Rec.SetRange("Equal Captions");
                        CurrPage.Update();
                    end;
                }
                action(ShowMissingNLDCaptions)
                {
                    Caption = 'Show Missing NLD Captions';
                    Image = Language;

                    trigger OnAction()
                    begin
                        Rec.SetRange("Caption NLD Ok", false);
                        Rec.SetRange("Caption ENU Ok");
                        Rec.SetRange("Caption DEU Ok");
                        Rec.SetRange("Equal Captions");
                        CurrPage.Update();
                    end;
                }
                action(ShowMissingDEUCaptions)
                {
                    Caption = 'Show Missing DEU Captions';
                    Image = Language;
                    Visible = false;

                    trigger OnAction()
                    begin
                        Rec.SetRange("Caption DEU Ok", false);
                        Rec.SetRange("Caption ENU Ok");
                        Rec.SetRange("Caption NLD Ok");
                        Rec.SetRange("Equal Captions");
                        CurrPage.Update();
                    end;
                }
                action(SameCaptions)
                {
                    Caption = 'Same Caption';
                    Image = Language;

                    trigger OnAction()
                    begin
                        XliffUniqTransHelper.SameCaptionNLD(Rec);

                        Rec.SetRange("Caption ENU Ok");
                        Rec.SetRange("Caption NLD Ok");
                        Rec.SetRange("Caption DEU Ok");
                        Rec.SetRange("Equal Captions", true);
                        CurrPage.Update();
                    end;
                }
                action(SameCaptionsDEU)
                {
                    Caption = 'Same Caption (DEU)';
                    Image = Language;
                    Visible = false;

                    trigger OnAction()
                    begin
                        XliffUniqTransHelper.SameCaptionDEU(Rec);

                        Rec.SetRange("Caption ENU Ok");
                        Rec.SetRange("Caption NLD Ok");
                        Rec.SetRange("Caption DEU Ok");
                        Rec.SetRange("Equal Captions", true);
                        CurrPage.Update();
                    end;
                }
                action(ActionShowAllCaptions)
                {
                    Caption = 'Show All Captions';
                    Image = Language;

                    trigger OnAction()
                    begin
                        ShowAllCaptions();
                    end;
                }
            }

            group(Validate)
            {
                Caption = 'Validate';

                action(ValidateValues)
                {

                    Caption = 'Validate';
                    Image = Approve;

                    trigger OnAction()
                    begin
                        XliffUniqTransHelper.ValidateUniqueValues(Rec.GetFilter(Origin));
                        CurrPage.Update();
                    end;
                }
                action(ShowIssues)
                {
                    Caption = 'Show Issues';

                    trigger OnAction()
                    begin
                        if Rec.GetFilter(Issues) <> '' then
                            Rec.SetRange(Issues)
                        else
                            Rec.SetFilter(Issues, '<>0');
                    end;
                }
                action(ShowErrors)
                {
                    Caption = 'Show Errors';
                    RunObject = page "Xliff Error Log TLS";
                    RunPageLink = "Source System Id" = field("Source System Id");
                }
            }

            group(Process)
            {
                Caption = 'Processing';

                action(UpdateCaptions)
                {
                    Caption = 'Update Captions';
                    Image = Change;

                    trigger OnAction()
                    begin
                        UpdateChanges();
                    end;
                }
                action(ProcessChanges)
                {
                    Caption = 'Process Changes';
                    Image = Refresh;

                    trigger OnAction()
                    begin
                        XliffUniqTransHelper.ProcessChanges(Rec.GetFilter(Origin));
                    end;
                }
                action(ExportXliff)
                {
                    Caption = 'Export Xliff';
                    Image = Export;
                    trigger OnAction()
                    begin
                        ExportDataToXliff();
                    end;
                }
                action(Reload)
                {
                    Caption = 'Reload';

                    trigger OnAction()
                    // var
                    // Origin: Text;
                    begin
                        ReloadOrigin();
                        // Origin := Rec.GetFilter(Origin);
                        // if Origin = '' then
                        //     exit;

                        // XliffUniqTransHelper.ReloadXliffFile(XliffImportManager.GetCurrentClientFilename());
                        // XliffUniqTransHelper.CopyUniqueValues(Origin);
                    end;
                }
            }
            group(Tasks)
            {
                Caption = 'Tasks';

                action(ActionName)
                {
                    Caption = 'Add to Source';
                    Image = Add;

                    trigger OnAction()
                    begin
                        if Rec.FindSet() then
                            repeat
                                XliffUniqTransHelper.AddToSource(Rec);
                            until Rec.Next() = 0;
                    end;
                }
            }
        }

        area(Navigation)
        {
            action(AllTranslations)
            {

                Caption = 'All Translations';
                // Promoted = true;
                // PromotedCategory = Process;
                // PromotedIsBig = true;
                // Image = Image;

                trigger OnAction()
                begin
                    ShowAllTranslations();
                end;
            }
        }

        area(Promoted)
        {
            actionref(UpdateCaptions_Promoted; UpdateCaptions) { }

            group(Check_Promoted)
            {
                Caption = 'Check';

                actionref(ShowMissingENUCaptions_Promoted; ShowMissingENUCaptions) { }
                actionref(ShowMissingNLDCaptions_Promoted; ShowMissingNLDCaptions) { }
                actionref(SameCaptions_Promoted; SameCaptions) { }
                actionref(ShowAllCaptions_Promoted; ActionShowAllCaptions) { }
            }
        }
    }

    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        // StyleExprManagement: Codeunit "Style Expr. Management TLS";
        XliffImportManager: Codeunit "Xliff Import Manager TLS";
        XliffUniqTransHelper: Codeunit "Xliff Uniq. Trans. Helper TLS";
        IsVisibleDEU: Boolean;
        FieldStyle, FieldStyleKey, FieldStyleNLD, LineStyleValidated : Text;

    trigger OnOpenPage()
    begin
        IsVisibleDEU := false;
        SetLanguagesVisible();
    end;

    trigger OnAfterGetRecord()
    begin
        SetStyle();
    end;

    local procedure UpdateChanges()
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        XliffLanguage: Enum "Xliff Language TLS";
        CurrentOrigin: Text[100];
    begin
        CurrentOrigin := XliffImportManager.GetCurrentOrigin();
        XliffOrigin.Get(CurrentOrigin);

        XliffAllTranslationHlp.ModifyCaptions(Rec, XliffLanguage::ENU, CurrentOrigin);
        XliffAllTranslationHlp.ModifyCaptions(Rec, XliffLanguage::NLD, CurrentOrigin);

        if XliffOrigin."Process DEU" then
            XliffAllTranslationHlp.ModifyCaptions(Rec, XliffLanguage::DEU, CurrentOrigin);

        CurrPage.Update();
    end;

    local procedure ExportDataToXliff()
    // var
    //     XliffOrigin: Record "Xliff Origin TLS";
    //     XliffExportToTLS: Report "Xliff Export To Xliff TLS";
    //     XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
    //     FileName: Text;
    //     CurrentOrigin: Text[100];
    begin
        XliffUniqTransHelper.ExportDataToXliff(Rec);

        // CurrentOrigin := XliffImportManager.GetCurrentOrigin();
        // if CurrentOrigin <> '' then begin
        //     XliffAllTranslationHlp.ProcessChanges(Rec);
        //     XliffExportToTLS.SetOrigin(CurrentOrigin);
        //     Commit();
        // end;
        // FileName := XliffImportManager.GetCurrentClientFilename();
        // FileName := XliffOrigin.ConvertToG(FileName);
        // XliffExportToTLS.SetFileName(FileName);
        // XliffExportToTLS.Run();
    end;

    local procedure ShowAllTranslations()
    var
        XliffUniqueTranslationTLS: Record "Xliff Unique Translation TLS";
    begin
        XliffUniqueTranslationTLS.SetFilter(Origin, 'BouwVision Source|Bluace Source|Base Application|System Application');
        Page.Run(Page::"Xliff All Unique Trans TLS", XliffUniqueTranslationTLS);
    end;

    local procedure SetStyle()
    begin
        FieldStyle := Format(PageStyle::Standard);
        FieldStyleNLD := Format(PageStyle::Standard);
        FieldStyleKey := Format(PageStyle::Standard);

        if UpperCase(Rec.Key) = UpperCase(Rec."Caption NLD") then begin
            FieldStyle := Format(PageStyle::Ambiguous);
            FieldStyleNLD := Format(PageStyle::Ambiguous);
        end;

        //NLD
        if Rec."Caption NLD" <> '' then begin
            if CopyStr(Rec."Caption NLD", 1, 1) = ' ' then
                if CopyStr(Rec."Caption NLD", 1, 2) <> ' ,' then
                    FieldStyleNLD := Format(PageStyle::Ambiguous);

            if BluaceFunctions.RightStr(Rec."Caption ENU", 1) = '.' then
                if BluaceFunctions.RightStr(Rec."Caption NLD", 1) <> '.' then
                    FieldStyleNLD := Format(PageStyle::Ambiguous);
        end;

        //Key
        FieldStyleKey := FieldStyle;
        if BluaceFunctions.RightStr(Rec.Key, 1) = ' ' then
            FieldStyleKey := Format(PageStyle::Ambiguous);

        SetLineStyleValidated();
    end;

    local procedure SetLineStyleValidated()
    begin
        LineStyleValidated := Format(PageStyle::Standard);

        if Rec."Caption ENU" <> Rec.Key then
            LineStyleValidated := Format(PageStyle::Unfavorable);
    end;

    local procedure SetLanguagesVisible()
    var
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        if Rec.FindFirst() then; //IGNORE
        if not XliffOrigin.Get(Rec.Origin) then
            exit;

        IsVisibleDEU := XliffOrigin."Process DEU";

        CurrPage."Xliff Unique Trans. Sub TLS".Page.SetVisibleDEU(IsVisibleDEU);
    end;

    procedure ReloadOrigin()
    var
        CurrentOrigin: Text;
    begin
        CurrentOrigin := XliffImportManager.GetCurrentOrigin();
        if CurrentOrigin = '' then
            exit;

        XliffUniqTransHelper.ReloadXliffFile(XliffImportManager.GetCurrentClientFilename());
        XliffUniqTransHelper.CopyUniqueValues(CurrentOrigin);
        ShowAllCaptions();
    end;

    local procedure ShowAllCaptions()
    begin
        Rec.SetRange("Caption ENU Ok");
        Rec.SetRange("Caption NLD Ok");
        Rec.SetRange("Caption DEU Ok");
        Rec.SetRange("Equal Captions");
        CurrPage.Update();
    end;
}
