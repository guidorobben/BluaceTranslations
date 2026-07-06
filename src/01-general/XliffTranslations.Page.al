page 83753 "Xliff Translations TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Translations';
    DeleteAllowed = false;
    Editable = false;
    PageType = List;
    SourceTable = "Xliff All Translation TLS";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin) { }
                field("trans-unit id"; Rec."trans-unit id")
                {
                    Visible = false;
                }
                field("Key"; Rec."Key")
                {
                    StyleExpr = FieldStyleKey;
                }
                field(Property; Rec.Property) { }
                field("Property Sub Type"; Rec."Property Sub Type") { }
                field(Issues; Rec.Issues)
                {
                    BlankZero = true;
                }
                field("Ignore Issues"; Rec."Ignore Issues") { }
                field("Caption ENU"; Rec."Caption ENU")
                {
                    StyleExpr = FieldStyleENU;
                }
                field("Caption NLD"; Rec."Caption NLD")
                {
                    StyleExpr = FieldStyleNLD;
                }
                field("Caption DEU"; Rec."Caption DEU")
                {
                    Visible = IsVisibleDEU;
                }
            }
        }
        area(FactBoxes)
        {
            part("Xliff Translation Part TLS"; "Xliff Translation Part TLS")
            {
                SubPageLink = Origin = field(Origin), "Line No." = field("Line No.");
            }
        }
    }

    actions
    {

        area(Processing)
        {
            group(ImportExport)
            {
                Caption = 'Import/Export';

                action(ImportExcel)
                {
                    Caption = 'Import Excel Source';
                    Ellipsis = true;
                    Image = Import;
                    RunObject = report "Import Excel Source TLS";

                    // trigger OnAction()
                    // begin

                    // end;
                }
                action(ImportXliff)
                {
                    Caption = 'Import Xliff';
                    Ellipsis = true;
                    Image = Import;

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.ImportXliffFile(Rec);
                    end;
                }
                action(ExportXliff)
                {
                    Caption = 'Export Xliff';
                    Ellipsis = true;
                    Image = Export;

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.ExportXliffFile(Rec);
                    end;
                }
                action(ImportBluaceSource)
                {
                    Caption = 'Import Bluace Source';
                    Ellipsis = true;
                    Image = ImportExcel;
                    RunObject = report "Import Excel Source TLS";
                }
                action(ExportBluaceSource)
                {
                    Caption = 'Export Bluace Source';
                    Ellipsis = true;
                    Image = ExportToExcel;
                    RunObject = report "Export Excel Source TLS";
                }
                action(Reload)
                {
                    Caption = 'Reload';

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.ReloadXliffFile(CurrentClientFilename);
                        Message('Reloaded');
                    end;
                }
            }
            group(TranslateGroupTLS)
            {
                Caption = 'Translate';

                action(CopyUniqueValues)
                {
                    Caption = 'Copy Unique Values';
                    Image = Copy;

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.CopyUniqueValues(Rec);
                    end;
                }
                action(ShowUniqueValues)
                {
                    Caption = 'Show Unique Values';
                    Image = Translations;
                    RunObject = page "Xliff Unique Translations TLS";
                }
                action(TranslateTLS)
                {
                    Caption = 'Translate';
                    trigger OnAction()
                    var
                        GoogleTranslateRest: Codeunit "Google Translate Rest TLS";
                    begin
                        Message(GoogleTranslateRest.Translate('en-US', 'nl-NL', 'Here I am.'));
                    end;
                }
            }
            group(Validation)
            {
                Caption = 'Validation';

                action(ValidateCaptions)
                {
                    Caption = 'Validate Captions';
                    Image = Approve;

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.ValidateAllValues(Rec.GetFilter(Origin));
                        CurrPage.Update();
                    end;
                }
                action(ShowIssues)
                {
                    Caption = 'Show Issues';

                    trigger OnAction()
                    begin
                        if Rec.GetFilter(Issues) <> '' then begin
                            Rec.SetRange(Issues);
                            Rec.SetRange("Ignore Issues");
                        end else begin
                            Rec.SetFilter(Issues, '<>0');
                            Rec.SetRange("Ignore Issues", false);
                        end;
                    end;
                }
                action(ShowIgnoredIssues)
                {
                    Caption = 'Show Ignored Issues';

                    trigger OnAction()
                    begin
                        if Rec.GetFilter("Ignore Issues") <> '' then
                            Rec.SetRange("Ignore Issues")
                        else
                            Rec.SetRange("Ignore Issues", false);
                    end;
                }
                action(ShowErrors)
                {
                    Caption = 'Show Errors';
                    RunObject = page "Xliff Error Log TLS";
                    RunPageLink = "Source System Id" = field("Source System Id");
                }
            }

            group(Setup)
            {
                Caption = 'Setup';

                action(XLiffOrigin)
                {
                    Caption = 'XLiff Origin';
                    Image = Setup;
                    RunObject = page "Xliff Origins TLS";
                }
                action(DeleteXliff)
                {
                    Caption = 'Delete Xliff';
                    Image = Delete;
                    RunObject = report "Xliff Delete Lines TLS";
                }
                action(CleanupBluaceSource)
                {
                    Caption = 'Cleanup Bluace Source';
                    Image = ClearLog;

                    trigger OnAction()
                    begin
                        XliffAllTranslationHlp.CleanupBluaceSource();
                    end;
                }
            }
        }

        area(Promoted)
        {
            group(ImportExport_Promoted)
            {
                Caption = 'Import/Export';

                actionref(ImportXliff_Promoted; ImportXliff) { }
                actionref(ImportBluaceSource_Promoted; ImportBluaceSource) { }
            }
            group(Translation_Promoted)
            {
                Caption = 'Translations';

                actionref(CopyUniqueValues_Promoted; CopyUniqueValues) { }
                actionref(ShowUniqueValues_Promoted; ShowUniqueValues) { }
            }
            group(Validation_Promoted)
            {
                Caption = 'Validation';

                actionref(ValidateCaptions_Promoted; ValidateCaptions) { }
                actionref(ShowIssues_Promoted; ShowIssues) { }
                actionref(ShowIgnoredIssues_Promoted; ShowIgnoredIssues) { }
                actionref(ShowErrors_Promoted; ShowErrors) { }
            }
            group(Setup_Promoted)
            {
                Caption = 'Setup';

                actionref(XLiffOrigin_Promoted; XLiffOrigin) { }
                actionref(DeleteXliff_Promoted; DeleteXliff) { }
                actionref(CleanupBluaceSource_Promoted; CleanupBluaceSource) { }
            }
        }
    }

    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        // StyleExprManagement: Codeunit "Style Expr. Management TLS";
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        // [InDataSet]
        IsVisibleDEU: Boolean;
        CurrentClientFilename: Text;
        FieldStyleENU, FieldStyleKey, FieldStyleNLD : Text;

    trigger OnOpenPage()
    begin
        IsVisibleDEU := false;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateControlStyle();
    end;

    local procedure UpdateControlStyle()
    begin
        FieldStyleKey := Format(PageStyle::Standard);
        FieldStyleENU := Format(PageStyle::Standard);
        FieldStyleNLD := Format(PageStyle::Standard);

        if UpperCase(Rec.Property) = 'TOOLTIP' then begin
            if BluaceFunctions.RightStr(Rec.Key, 1) <> '.' then
                FieldStyleKey := Format(PageStyle::Ambiguous);

            if BluaceFunctions.RightStr(Rec."Caption ENU", 1) <> '.' then
                FieldStyleENU := Format(PageStyle::Ambiguous);

            if BluaceFunctions.RightStr(Rec."Caption NLD", 1) <> '.' then
                FieldStyleNLD := Format(PageStyle::Ambiguous);
        end;
    end;
}
