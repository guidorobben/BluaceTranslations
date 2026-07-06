report 83755 "Xliff Import Xliff From TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Import Xliff From';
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

                    field(FileNameControl; ClientFilename)
                    {
                        ApplicationArea = All;
                        Caption = 'Filename';

                        trigger OnAssistEdit()
                        begin
                            SelectFile();
                        end;

                    }
                }
            }
        }
    }

    var
        // FileManagement: Codeunit "File Management";
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        XMLFileInStream: InStream;
        ClientFilename: Text;
        // FileName: Text;
        ServerFileName: Text;
        Origin: Text[100];
    // SourceType: Text[250];

    trigger OnPreReport()
    begin
        Origin := XliffAllTranslationHlp.ImportFromXLiff(XMLFileInStream, ServerFileName, ClientFilename, false);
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
        ClientFilename := FilePath;
        exit(FilePath);

        // UploadIntoStream(DialogTitleTxt, '', AppFileFilterTxt, FilePath, FileStream);
    end;

    procedure GetOrigin() Result: Text[100]
    begin
        Result := Origin;
    end;

    procedure GetClientFilename() Result: Text
    begin
        exit(ClientFilename);
    end;

    // procedure GetFileInStream(var FileInstream: InStream)
    // begin
    //     FileInstream
    // end;
}
