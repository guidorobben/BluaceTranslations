page 83757 "Xliff Ignore Error TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Ignore Error';
    PageType = List;
    SourceTable = "Xliff Ignore Error TLS";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin) { }
                field(HashCode; Rec.HashCode) { }
            }
        }
    }
}
