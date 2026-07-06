page 83758 "xliff test all"
{
    ApplicationArea = All;
    Caption = 'xliff test all';
    PageType = List;
    SourceTable = "Xliff All Translation TLS";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin) { }
                field(HashCode; Rec.HashCode) { }
                field("Key"; Rec."Key") { }
                field("Caption ENU"; Rec."Caption ENU") { }
                field("Caption NLD"; Rec."Caption NLD") { }
            }
        }
    }
}
