tableextension 83750 "XML Buffer TLS" extends "XML Buffer"
{
    DrillDownPageId = "Open XML TLS";
    LookupPageId = "Open XML TLS";

    keys
    {
        key(PathTLS; Path) { }
        key(ParentNameTLS; "Parent Entry No.", Type, Name) { }
    }

    var
        XMLBufferHelperTLS: Codeunit "XML Buffer Helper TLS";

    procedure SelectSingleNode(XPath: Text; var XMLBuffer: Record "XML Buffer"): Text
    begin
        exit(XMLBufferHelperTLS.SelectSingleNode(XPath, XMLBuffer));
        // XMLBuffer.Reset();
        // XMLBuffer.SetFilter(Path, XPath);
        // if XMLBuffer.FindFirst() then
        //     exit(XMLBuffer.Value);
    end;

    procedure SelectNodes(XPath: Text; var XMLBuffer: Record "XML Buffer")
    begin
        XMLBuffer.Reset();
        XMLBuffer.SetCurrentKey(Path);
        XMLBuffer.SetFilter(Path, XPath);
        // if XMLBuffer.FindSet();
    end;

    procedure GetAttributes(var XMLBuffer: Record "XML Buffer")
    begin
        XMLBuffer.Reset();
        XMLBuffer.SetCurrentKey("Parent Entry No.", Type);
        XMLBuffer.SetRange("Parent Entry No.", Rec."Entry No.");
        XMLBuffer.SetRange(Type, XMLBuffer.Type::Attribute);
        // if XMLBuffer.FindSet() then;
    end;

    procedure GetAttribute(Name: Text; var XMLBuffer: Record "XML Buffer"): Text
    begin
        exit(XMLBufferHelperTLS.GetAttribute(Rec, Name, XMLBuffer));

        // XMLBuffer.Reset();
        // XMLBuffer.SetLoadFields(Value);
        // XMLBuffer.SetCurrentKey("Parent Entry No.", Type, Name);
        // XMLBuffer.SetRange("Parent Entry No.", Rec."Entry No.");
        // XMLBuffer.SetRange(Type, XMLBuffer.Type::Attribute);
        // XMLBuffer.SetRange(Name, Name);
        // if XMLBuffer.FindFirst() then
        //     exit(XMLBuffer.Value);
    end;

    procedure GetChildElements(var XMLBuffer: Record "XML Buffer")
    begin
        XMLBuffer.Reset();
        XMLBuffer.SetCurrentKey("Parent Entry No.", Type);
        XMLBuffer.SetRange("Parent Entry No.", Rec."Entry No.");
        XMLBuffer.SetRange(Type, XMLBuffer.Type::Element);
        // if XMLBuffer.FindSet() then;
    end;

    procedure GetValueTLS(var Value: Integer; Fatal: Boolean)
    begin
        Value := (XMLBufferHelperTLS.GetValueAsInteger(Rec, Fatal));
    end;

    procedure GetValueTLS(var Value: Decimal; Fatal: Boolean)
    begin
        Value := XMLBufferHelperTLS.GetValueAsDecimal(Rec, Fatal);
    end;

    procedure GetValueTLS(var Value: Date; Fatal: Boolean)
    begin
        Value := XMLBufferHelperTLS.GetValueAsDate(Rec, Fatal);
    end;

    procedure GetValueTLS(var Value: Boolean; Fatal: Boolean)
    begin
        Value := XMLBufferHelperTLS.GetValueAsBoolean(Rec, Fatal);
    end;

    procedure LoadFromXMLDocumentTLS(Document: XmlDocument)
    begin
        XMLBufferHelperTLS.LoadFromXMLDocument(Rec, Document);
    end;
}