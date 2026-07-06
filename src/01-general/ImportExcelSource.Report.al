report 83751 "Import Excel Source TLS"
{
    ApplicationArea = All;
    Caption = 'Import Excel Source';
    Permissions =
        tabledata "Excel Buffer" = RD,
        tabledata "Xliff All Translation TLS" = R,
        tabledata "Xliff Origin TLS" = R;
    ProcessingOnly = true;
    UsageCategory = Tasks;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(ExcelFileNameControl; ExcelFileName)
                    {
                        ApplicationArea = All;
                        Caption = 'Filename';

                        trigger OnDrillDown()
                        begin
                            ExcelFileName := SelectFile(FileInStream);
                        end;
                    }
                }
            }
        }

    }

    var
        ExcelBuffer: Record "Excel Buffer";
        FileManagement: Codeunit "File Management";
        // XliffTranslationHelperTLS: Codeunit "Xliff Translation Helper TLS";
        FileInStream: InStream;
        ExcelFileName: Text;


    trigger OnPreReport()
    var
        XliffImportExportExcel: Codeunit "Xliff Import/Export Excel TLS";
        // LanguageName: Text;
        // LanguageID: Integer;
        // SyncModeValue: Enum "Extension Sync Mode";
        // ForceSyncQst: Label 'Are you sure that you want to force the schema update for this extension? Forcing schema updates can lead to unintentional data loss if invoked improperly.';
        // DialogTitleTxt: Label 'Select .xml';
        _FileInstream: InStream;
        // TempBlob: Codeunit "Temp Blob";
        AppFileFilterTok: Label 'Excel Files|*.xlsx', Locked = true;
        FilePath: Text;
    begin
        ExcelBuffer.DeleteAll(false);
        if not UploadIntoStream('Select File', '', AppFileFilterTok, FilePath, _FileInstream) then
#pragma warning disable LC0048
            Error('Upload in stream error');
#pragma warning restore LC0048
        // Open Excel and read data into Excelbuffer
        // ServerFileName := FileManagement.UploadFileSilent(ExcelFileName);
        // ExcelBuffer.OpenBook(FileInStream, Worksheet_gtxt);

        Message(FileManagement.GetFileName(FilePath));
        if FilePath = '' then
#pragma warning disable LC0048
            Error('No File Selected');
#pragma warning restore LC0048

        ExcelBuffer.OpenBookStream(_FileInstream, 'Translations');
        ExcelBuffer.ReadSheet();
        // ExcelBuffer.SelectSheetsNameStream(_FileInstream);

        // Collect data from Excelbuffer and import it into the Translation table.
        //BVTranslations_grec.ImportFromExcel;
        //Translations_mgt_gcdu.ImportFromExcel;
        // XliffTranslationHelperTLS.ImportFromExcel(ExcelBuffer);
        XliffImportExportExcel.ImportFromExcel(ExcelBuffer);
        CreateUniqueTranslations();
    end;

    trigger OnPostReport()
    var
        ImportCompleteMsg: Label 'Excel file imported.';
    begin
        Message(ImportCompleteMsg);
    end;

    procedure SelectFile(var _FileInstream: InStream) File: Text
    var
        AppFileFilterTok: Label 'Excel Files|*.xlsx', Locked = true;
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
        UploadIntoStream('Select File', '', AppFileFilterTok, FilePath, _FileInstream);
        exit(FilePath);
        // UploadIntoStream(DialogTitleTxt, '', AppFileFilterTxt, FilePath, FileStream);
    end;

    local procedure CreateUniqueTranslations()
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        XliffAllTranslation.CopyUniqueValues(XliffOrigin.Bluace());
    end;
}
