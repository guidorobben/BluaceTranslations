report 83750 "Export Excel Source TLS"
{
    ApplicationArea = All;
    Caption = 'Export Excel';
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

                    field(ExcelFileNameControl; ExcelFileName)
                    {
                        ApplicationArea = All;
                        Caption = 'Filename';

                        trigger OnDrillDown()
                        begin
                            ExcelFileName := SelectFile(FileInStream);
                        end;
                    }
                    field(SourceControl; Source)
                    {
                        ApplicationArea = All;
                        Caption = 'Filename';
                        OptionCaption = 'Microsoft,Bluace';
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
        FileInStream: InStream;
        Source: Option Microsoft,Bluace;
        ExcelFileName: Text;

    trigger OnPreReport()
    var
        XliffImportExportExcel: Codeunit "Xliff Import/Export Excel TLS";
    // ServerFileName: Text;
    // FileManagement: Codeunit "File Management";
    // ExcelBuffer: Record "Excel Buffer";
    begin
        // Collect data in Excelbuffer
        //BVTranslations_grec.SetSourceFile(Source_gopt);
        //BVTranslations_grec.ExportToExcel;

        // TranslationManagement.ExportToExcel_VERVALLEN();
        XliffImportExportExcel.ExportToExcel();
        // Line above replaces code below.
        //ExportToExcel;
        // End replacement

        // ServerFileName := FileManagement.ServerTempFileName('xlsx');

        // Create Excel-file and export Excelbuffer to Excel
        // ExcelBuffer.CreateBookAndOpenExcel();
        //ExcelBuffer.create
        //ExcelBuffer.CreateBook(ServerFileName, 'Translations');
        //ExcelBuffer.WriteSheet('', '', '');
        //ExcelBuffer.CloseBook();
        //ExcelBuffer.OpenExcel();
        // FileMgt_gcdu.DownloadToFile(ServerFileName, ExcelFileName_gtxt);

        // When using the ExcelBuffer functionality to create an Excel-file (xlsx) the data in the file
        // is stored in a way that the ForNav translation function to convert the XLSX to XLF can't deal with the Excel-file.
        // Therefore the file is opened invisible in Excel and stored in order to make sure the format is correct.
        // CLEAR(Excel_gaut);
        // IF NOT CREATE(Excel_gaut, TRUE, TRUE) THEN;

        // Excel_gaut.Workbooks.Open(ExcelFileName_gtxt);
        // Excel_gaut.ActiveWorkbook.Save;
        // Excel_gaut.ActiveWorkbook.Close;
        // CLEAR(Excel_gaut);

    end;

    trigger OnPostReport()
    begin
        // MESSAGE(STRSUBSTNO(FileCreated_gtxc, ExcelFileName_gtxt));
        Message('Created');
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

}
