report 83754 "Xliff Export To Xliff TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Export To TLS';
    Permissions =
        tabledata "Xliff Origin TLS" = R;
    ProcessingOnly = true;
    UsageCategory = Tasks;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(options)
                {
                    Caption = 'Options';

                    field(FileNameControl; AllFileNames[1])
                    {
                        ApplicationArea = All;
                        Caption = 'Filename';

                        trigger OnAssistEdit()
                        begin
                            SelectFile();
                        end;
                    }
                    field(LanguageControl; XliffLanguage)
                    {
                        ApplicationArea = All;
                        Caption = 'Language';
                    }
                    field(OriginControl; GlobalOrigin)
                    {
                        ApplicationArea = All;
                        Caption = 'Origin';
                        TableRelation = "Xliff Origin TLS".Origin where("Enabled for Export" = const(true));
                    }
                }
            }
        }
    }

    var
        BluaceFunctions: Codeunit "Bluace Functions TLS";
        XliffExportXliffMethh: Codeunit "Xliff Export Xliff Meth. TLS";
        BuildBoth: Boolean;
        XliffLanguage: Enum "Xliff Language TLS";
        XMLFileInStream: InStream;
        // SelectFileCaptionTxt: Label 'Select a file';
        // XLiffFileTxt: Label 'Xliff Translationfile (*.xlf)|*.xlf';
        AllFileNames: array[4] of Text;
        GlobalOrigin: Text[100];
    // ClientFilename: Text;

    trigger OnPreReport()
    var
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        XliffOrigin.Get(GlobalOrigin);
        if not BuildBoth then
            XliffExportXliffMethh.ExportToXLiff(AllFileNames[1], XliffLanguage, GlobalOrigin)
        else begin
            XliffExportXliffMethh.ExportToXLiff(AllFileNames[2], XliffLanguage::ENU, GlobalOrigin);
            XliffExportXliffMethh.ExportToXLiff(AllFileNames[3], XliffLanguage::NLD, GlobalOrigin);
            if XliffOrigin."Process DEU" then
                XliffExportXliffMethh.ExportToXLiff(AllFileNames[4], XliffLanguage::DEU, GlobalOrigin);
        end;
    end;

    procedure SetOrigin(NewGlobalOrigin: Text[100])
    begin
        GlobalOrigin := NewGlobalOrigin;
    end;

    procedure SetFileName(FileName: Text)
    begin
        ProcessFilename(FileName);
    end;

    // local procedure FileNamerOnAssistEdit();
    // begin
    //     AllFileNames[1] := BluaceFunctions.SaveFileDialog(SelectFileCaptionTxt, '', 4, XLiffFileTxt, 1);

    //     if AllFileNames[1] <> '' then
    //         ProcessFilename(AllFileNames[1]);
    // end;

    local procedure ProcessFilename(FileName: Text)
    var
        XliffOrigin: Record "Xliff Origin TLS";
        Lang: Code[30];
        CurrentLanguage: Enum "Xliff Language TLS";
    begin
        AllFileNames[1] := FileName;
        Lang := BluaceFunctions.RightStr(AllFileNames[1], 7);
        Lang := UpperCase(Lang);

        case Lang of
            '.ENU.XLF':
                CurrentLanguage := CurrentLanguage::ENU;
            '.NLD.XLF':
                CurrentLanguage := CurrentLanguage::NLD;
            '.DEU.XLF':
                CurrentLanguage := CurrentLanguage::DEU;
        end;

        BuildBoth := true;
        AllFileNames[2] := AllFileNames[1];
        AllFileNames[3] := AllFileNames[1];
        AllFileNames[4] := AllFileNames[1];

        XliffOrigin.Get(GlobalOrigin);
        if XliffOrigin."Target File ENU" <> '' then begin
            BluaceFunctions.ReplaceStr(AllFileNames[2], '.g.', XliffOrigin."Target File ENU", true);
            BluaceFunctions.ReplaceStr(AllFileNames[3], '.g.', XliffOrigin."Target File NLD", true);
        end else begin
            BluaceFunctions.ReplaceStr(AllFileNames[2], '.g.', '.ENU.', true);
            BluaceFunctions.ReplaceStr(AllFileNames[3], '.g.', '.NLD.', true);
            BluaceFunctions.ReplaceStr(AllFileNames[4], '.g.', '.DEU.', true);
        end;
    end;

    procedure SelectFile() File: Text
    var
        // AppFileFilterTxt: Label 'XML Files|*.xml', Locked = true;
        AppFileFilterTxt: Label 'Xliff Translationfile (*.xlf)|*.xlf';
        // LanguageName: Text;
        // LanguageID: Integer;
        // SyncModeValue: Enum "Extension Sync Mode";
        // ForceSyncQst: Label 'Are you sure that you want to force the schema update for this extension? Forcing schema updates can lead to unintentional data loss if invoked improperly.';
        // DialogTitleTxt: Label 'Select .xml';
        // filepath: text;
        // p: page "Upload And Deploy Extension"


        // DeployToValue: Enum "Extension Deploy To";
        FilePath: Text;

    begin
        UploadIntoStream('Select File', '', AppFileFilterTxt, FilePath, XMLFileInStream);
        AllFileNames[1] := FilePath;
        ProcessFilename(AllFileNames[1]);
        exit(FilePath);

        // UploadIntoStream(DialogTitleTxt, '', AppFileFilterTxt, FilePath, FileStream);
    end;
}
