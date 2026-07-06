page 83751 "Xliff All Unique Trans TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff All Unique Trans';
    PageType = List;
    SourceTable = "Xliff Unique Translation TLS";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin) { }
                field("Key"; Rec."Key") { }
                field("Caption ENU"; Rec."Caption ENU") { }
                field("Caption NLD"; Rec."Caption NLD") { }
                field("Caption DEU"; Rec."Caption DEU") { }
            }
        }
    }
}
