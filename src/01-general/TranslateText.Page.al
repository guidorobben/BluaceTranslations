page 83750 "Translate Text TLS"
{
    ApplicationArea = All;
    Caption = 'Translate Text';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Source';

                field(SourceTextControl; SourceText)
                {
                    Caption = 'Source Text';
                    MultiLine = true;
                    ShowCaption = false;
                }
            }
            group(Translated)
            {
                Caption = 'Translated';

                field(DestinationText; DestinationText)
                {
                    Caption = 'Destination Text';
                    MultiLine = true;
                    ShowCaption = false;
                }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TranslateTextENNL)
            {
                Caption = 'Translate (EN-NL)';
                ShortcutKey = 'F9';

                trigger OnAction()
                begin
                    TranslateENNL();
                end;
            }
            action(TranslateTextNLEN)
            {
                Caption = 'Translate (NL-EN)';
                ShortcutKey = 'F9';

                trigger OnAction()
                begin
                    TranslateNLEN();
                end;
            }
            action(Switch)
            {
                Caption = 'Switch';
                Image = Interaction;

                trigger OnAction()
                begin
                    SwitchValues();
                end;
            }
        }

        area(Promoted)
        {
            actionref(TranslateTextENNL_Promoted; TranslateTextENNL) { }
            actionref(TranslateTextNLEN_Promoted; TranslateTextNLEN) { }
            actionref(Switch_Promoted; Switch) { }
        }
    }

    var
        GoogleTranslateRest: Codeunit "Google Translate Rest TLS";
        DestinationText, SourceText : Text;
        DestinationLang, SourceLang : Text[10];

    procedure TranslateENNL()
    begin
        if SourceText = '' then
            exit;

        SourceLang := 'en-US';
        DestinationLang := 'nl-NL';
        DestinationText := GoogleTranslateRest.Translate(SourceLang, DestinationLang, SourceText);
    end;

    procedure TranslateNLEN()
    begin
        if SourceText = '' then
            exit;

        SourceLang := 'nl-NL';
        DestinationLang := 'en-US';
        DestinationText := GoogleTranslateRest.Translate(SourceLang, DestinationLang, SourceText);
    end;

    local procedure SwitchValues()
    var
        TempSourceText: Text;
    begin
        TempSourceText := SourceText;
        SourceText := DestinationText;
        DestinationText := TempSourceText;
    end;
}