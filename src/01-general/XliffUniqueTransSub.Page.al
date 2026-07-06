page 83755 "Xliff Unique Trans. Sub TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Unique Trans. Sub TLS';
    InsertAllowed = false;
    PageType = ListPart;
    SourceTable = "Xliff Unique Translation TLS";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Priority; Rec.Priority)
                {
                    Editable = false;
                    StyleExpr = LineStyle;
                }
                field(Origin; Rec.Origin)
                {
                    Editable = false;
                }
                field("Key"; Rec."Key")
                {
                    Editable = false;
                }
                field("Caption ENU"; Rec."Caption ENU") { }
                field("Caption NLD"; Rec."Caption NLD") { }
                field("Caption DEU"; Rec."Caption DEU")
                {
                    Visible = IsVisibleDEU;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AddtoBLCSource)
            {
                Caption = 'Add to BLC Source';
                Image = Add;

                trigger OnAction()
                begin
                    XliffUniqTransHelper.AddToSource(Rec);
                end;
            }
            action(AddtoBLCSourceAndENU)
            {
                Caption = 'Add to BLC Source And ENU';
                Image = Add;

                trigger OnAction()
                begin
                    XliffUniqTransHelper.AddToSource(Rec);
                    if Rec.FindFirst() then
                        Rec.CopyKeyToENU();
                end;
            }
            action(ActionCopyKeytoENU)
            {
                Caption = 'Copy Key to ENU';
                Image = Copy;

                trigger OnAction()
                begin
                    Rec.CopyKeyToENU();
                end;
            }
            action(CopyDEUtoSource)
            {
                Caption = 'Copy DEU to Source';

                trigger OnAction()
                begin
                    DoCopyDEUToSource();
                end;
            }
            action(Delete)
            {
                Caption = 'Delete';

                trigger OnAction()
                var
                    ConfirmManagement: Codeunit "Confirm Management";
                begin
                    Rec.TestField(Priority, 1);

                    if ConfirmManagement.GetResponse('Delete?', true) then
                        Rec.Delete(true);
                end;
            }
            action(DeleteSource)
            {
                Caption = 'Delete Source';

                trigger OnAction()
                begin
                    XliffAllTranslationHlp.DeleteSource(Rec);
                end;
            }
            action(TooltipNLD)
            {
                Caption = 'Tooltip NLD';

                trigger OnAction()
                begin
                    Rec.Validate("Caption NLD", 'Hiermee wordt de waarde opgegeven van VELD.');
                end;
            }
            action(ShowDEU)
            {
                Caption = 'DEU';

                trigger OnAction()
                begin
                    IsVisibleDEU := not IsVisibleDEU;
                    CurrPage.Update();
                end;
            }
        }
    }

    var
        // StyleExprManagement: Codeunit "Style Expr. Management TLS";
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        XliffUniqTransHelper: Codeunit "Xliff Uniq. Trans. Helper TLS";
        IsVisibleDEU: Boolean;
        LineStyle: Text;
        LineStyleValidatedENU: Text;
        LineStyleValidatedNLD: Text;

    trigger OnOpenPage()
    begin
        IsVisibleDEU := false;
    end;

    trigger OnAfterGetRecord()
    begin
        SetLineStyle();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SetLineStyle();
    end;

    local procedure SetLineStyle()
    var
        XliffOrigin: Record "Xliff Origin TLS";
    begin
        LineStyle := Format(PageStyle::Standard);
        if Rec.Origin in [XliffOrigin.Bluace(), XliffOrigin.BouwVision()] then
            LineStyle := Format(PageStyle::Strong);

        if Rec.Origin = XliffOrigin.BaseApplicaton() then
            LineStyle := Format(PageStyle::Favorable);

        if Rec.Origin = XliffOrigin.SystemApplication() then
            LineStyle := Format(PageStyle::Ambiguous);

        SetLineStyleValidated();
    end;

    local procedure SetLineStyleValidated()
    begin
        LineStyleValidatedENU := Format(PageStyle::Standard);
        LineStyleValidatedNLD := Format(PageStyle::Standard);

        if Rec."Caption ENU" <> Rec.Key then
            LineStyleValidatedENU := Format(PageStyle::Unfavorable);

        if Rec."Caption ENU" <> '' then
            if CopyStr(Rec."Caption ENU", 1, 1) = ' ' then
                LineStyleValidatedENU := Format(PageStyle::Unfavorable);

        if Rec."Caption NLD" <> '' then begin
            if CopyStr(Rec."Caption NLD", 1, 1) = ' ' then
                LineStyleValidatedNLD := Format(PageStyle::Unfavorable);

            if XliffAllTranslationHlp.RightStr(Rec."Caption ENU", 1) = '.' then
                if XliffAllTranslationHlp.RightStr(Rec."Caption NLD", 1) <> '.' then
                    LineStyleValidatedNLD := Format(PageStyle::Unfavorable);
        end;
    end;

    procedure SetVisibleDEU(IsVisible: Boolean)
    begin
        //IsVisibleDEU := IsVisible;
        //MESSAGE(FORMAT(IsVisibleDEU));
        //CurrPage.UPDATE;
    end;

    procedure DoCopyDEUToSource()
    var
        XliffOrigin: Record "Xliff Origin TLS";
        XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
    begin
        XliffUniqueTranslation.SetFilter(Origin, '%1|%2', XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        XliffUniqueTranslation.SetRange(HashCode, Rec.HashCode);
        if XliffUniqueTranslation.FindFirst() then begin
            XliffUniqueTranslation.Validate("Caption DEU", Rec."Caption DEU");
            XliffUniqueTranslation.Modify(true);
        end;
    end;
}
