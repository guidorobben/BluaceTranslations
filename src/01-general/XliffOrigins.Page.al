page 83759 "Xliff Origins TLS"
{
    ApplicationArea = All;
    Caption = 'Xliff Origins';
    PageType = List;
    SourceTable = "Xliff Origin TLS";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Origin; Rec.Origin) { }
                field("Enabled for Export"; Rec."Enabled for Export") { }
                field(Editable; Rec.Editable) { }
                field(Priority; Rec.Priority) { }
                field("Target File ENU"; Rec."Target File ENU") { }
                field("Target File NLD"; Rec."Target File NLD") { }
                field("Target File DEU"; Rec."Target File DEU") { }
                field("Process DEU"; Rec."Process DEU") { }
            }
        }
    }
}
