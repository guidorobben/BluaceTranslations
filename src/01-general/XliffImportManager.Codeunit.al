codeunit 83756 "Xliff Import Manager TLS"
{
    SingleInstance = true;

    var
        CurrentFileName: Text;
        CurrentOrigin: Text[100];

    procedure SetCurrentClientFilename(ClientFilename: Text)
    begin
        CurrentFileName := ClientFilename
    end;

    procedure GetCurrentClientFilename() Result: Text
    begin
        exit(CurrentFileName);
    end;

    procedure SetCurrentOrigin(Origin: Text[100])
    begin
        CurrentOrigin := Origin;
    end;

    procedure GetCurrentOrigin(): Text[100]
    begin
        exit(CurrentOrigin)
    end;
}
