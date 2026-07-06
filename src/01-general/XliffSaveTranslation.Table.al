table 83754 "Xliff Save Translation TLS"
{
    Caption = 'Xliff Save Translation';
    DataClassification = CustomerContent;

    fields
    {
        field(1; HashCode; Code[128])
        {
            Caption = 'HashCode';
        }
        field(2; Origin; Text[100])
        {
            Caption = 'Origin';
        }
        field(101; "Caption ENU"; Text[2048])
        {
            Caption = 'Caption ENU';
        }
        field(102; "Caption NLD"; Text[2048])
        {
            Caption = 'Caption NLD';
        }
        field(103; "Caption DEU"; Text[2048])
        {
            Caption = 'Caption DEU';
        }
    }

    keys
    {
        key(PK; HashCode, Origin)
        {
            Clustered = true;
        }
    }
}
