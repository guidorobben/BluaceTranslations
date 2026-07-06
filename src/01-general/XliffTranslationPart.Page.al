page 83756 "Xliff Translation Part TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Translation Part TLS';
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    PageType = CardPart;
    SourceTable = "Xliff All Translation TLS";

    layout
    {
        area(Content)
        {
            group(XliffData)
            {
                Caption = 'Xliff Data';

                field(Origin; Rec.Origin) { }
                field("trans-unit id"; Rec."trans-unit id") { }
                field("Note Xliff"; Rec."Note Xliff") { }
                field("Node Developer"; Rec."Node Developer") { }
                field("al-object-target"; Rec."al-object-target") { }
                field(Property; Rec.Property) { }
            }
            group(Translations)
            {
                Caption = 'Transations';

                field("Key"; Rec."Key") { }
                field("Caption ENU"; Rec."Caption ENU") { }
                field("Caption NLD"; Rec."Caption NLD") { }
                field("Caption DEU"; Rec."Caption DEU") { }
            }
        }
    }
}
