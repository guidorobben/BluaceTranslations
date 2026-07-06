codeunit 83754 "Xliff Export Xliff Meth. TLS"
{
    Permissions =
        tabledata "Xliff All Translation TLS" = R;

    procedure ExportToXLiff(XMLFileName: Text; Language: Enum "Xliff Language TLS"; Origin: Text[100])
    var
        XliffAllTranslations: Record "Xliff All Translation TLS";
        // FileManagement: Codeunit "File Management";
        XMLDOMManagement: Codeunit "XML DOM Management";
        StatusDialog: Dialog;
        ExportXLiffTxt: Label 'Exporting Xliff File @1@@@@@@@@@@';
        // ServerFileName: Text;
        SourceLanguagecode: Text[10];
        TargetLanguagecode: Text[10];
        // XMLDoc: XmlDocument;
        NodeArray: array[10] of XmlNode;
    begin
        // Export lines from "All Translations" to XLiff.
        StatusDialog.Open(ExportXLiffTxt);

        case Language of
            Language::ENU:
                begin
                    SourceLanguagecode := 'en-US';
                    TargetLanguagecode := 'en-US';
                end;
            Language::NLD:
                begin
                    SourceLanguagecode := 'en-US';
                    TargetLanguagecode := 'nl-NL';
                end;
            Language::DEU:
                begin
                    SourceLanguagecode := 'en-US';
                    TargetLanguagecode := 'de-DE';
                end;
        end;

        // Can only be done for a specific origin.
        if Origin = '' then
            Error('');

        //////XMLDoc := XMLDoc.XmlDocument;

        // Create Header Data
        //////NodeArray[1] := XMLDoc.SetDeclaration('1.0', 'UTF-8', '');
        //////XMLDoc.AppendChild(NodeArray[1]);

        //////NodeArray[1] := XMLDoc.CreateElement('xliff');
        XMLDOMManagement.AddAttribute(NodeArray[1], 'version', '1.2');
        XMLDOMManagement.AddAttribute(NodeArray[1], 'xmlns', 'urn:oasis:names:tc:xliff:document:1.2');
        XMLDOMManagement.AddAttribute(NodeArray[1], 'xmlns:xsi', 'http://www.w3.org/2001/XMLSchema-instance');
        XMLDOMManagement.AddAttribute(NodeArray[1], 'xsi:schemaLocation', 'urn:oasis:names:tc:xliff:document:1.2 xliff-core-1.2-transitional.xsd');
        //XMLMgt_gcdu.AddAttributeWithPrefix(NodeArray[1], 'Guido','pre','suf','urn:oasis:names:tc:xliff:document:1.2 xliff-core-1.2-transitional.xsd');

        //////XMLDoc.AppendChild(NodeArray[1]);

        XMLDOMManagement.AddElement(NodeArray[1], 'file', '', '', NodeArray[2]);
        XMLDOMManagement.AddAttribute(NodeArray[2], 'datatype', 'xml');
        XMLDOMManagement.AddAttribute(NodeArray[2], 'source-language', SourceLanguagecode);
        XMLDOMManagement.AddAttribute(NodeArray[2], 'target-language', TargetLanguagecode);
        XMLDOMManagement.AddAttribute(NodeArray[2], 'original', Origin);

        XMLDOMManagement.AddElement(NodeArray[2], 'body', '', '', NodeArray[3]);
        XMLDOMManagement.AddElement(NodeArray[3], 'group', '', '', NodeArray[4]);
        XMLDOMManagement.AddAttribute(NodeArray[4], 'id', 'body');


        XliffAllTranslations.SetCurrentKey(Origin, "Line No.");
        XliffAllTranslations.SetRange(Origin, Origin);

        case Language of
            Language::ENU:
                XliffAllTranslations.SetFilter("Caption ENU", '<>%1', '');
            Language::NLD:
                XliffAllTranslations.SetFilter("Caption NLD", '<>%1', '');
            Language::DEU:
                XliffAllTranslations.SetFilter("Caption DEU", '<>%1', '');
        end;

        //Translation Lines
        ExportTranslationsLines(XliffAllTranslations, NodeArray, Language);
    end;

    local procedure ExportTranslationsLines(var XliffAllTranslation: Record "Xliff All Translation TLS"; var NodeArray: array[10] of XmlNode; Language: Enum "Xliff Language TLS")
    var
        XMLDOMManagement: Codeunit "XML DOM Management";
        StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
    begin
        if XliffAllTranslation.FindSet() then begin
            Counter := 0;
            CounterTotal := XliffAllTranslation.Count();

            repeat

                Counter += 1;
                StatusDialog.Update(1, Round(Counter * (9999 / CounterTotal), 1, '='));

                XMLDOMManagement.AddElement(NodeArray[4], 'trans-unit', '', '', NodeArray[5]);
                XMLDOMManagement.AddAttribute(NodeArray[5], 'id', XliffAllTranslation."trans-unit id");
                if XliffAllTranslation.maxwidth <> '' then
                    XMLDOMManagement.AddAttribute(NodeArray[5], 'maxwidth', XliffAllTranslation.maxwidth);
                XMLDOMManagement.AddAttribute(NodeArray[5], 'size-unit', 'char');
                XMLDOMManagement.AddAttribute(NodeArray[5], 'translate', 'yes');
                XMLDOMManagement.AddAttribute(NodeArray[5], 'xml:space', 'preserve');
                if XliffAllTranslation."al-object-target" <> '' then
                    XMLDOMManagement.AddAttribute(NodeArray[5], 'al-object-target', XliffAllTranslation."al-object-target");
                XMLDOMManagement.AddElement(NodeArray[5], 'source', XliffAllTranslation.Key, '', NodeArray[6]);

                case Language of
                    Language::ENU:
                        XMLDOMManagement.AddElement(NodeArray[5], 'target', XliffAllTranslation."Caption ENU", '', NodeArray[6]);
                    Language::NLD:
                        XMLDOMManagement.AddElement(NodeArray[5], 'target', XliffAllTranslation."Caption NLD", '', NodeArray[6]);
                    Language::DEU:
                        XMLDOMManagement.AddElement(NodeArray[5], 'target', XliffAllTranslation."Caption DEU", '', NodeArray[6]);
                end;

                XMLDOMManagement.AddAttribute(NodeArray[6], 'state', 'translated');
                XMLDOMManagement.AddElement(NodeArray[5], 'note', XliffAllTranslation."Node Developer", '', NodeArray[6]);
                XMLDOMManagement.AddAttribute(NodeArray[6], 'from', 'Developer');
                XMLDOMManagement.AddAttribute(NodeArray[6], 'annotates', 'general');
                XMLDOMManagement.AddAttribute(NodeArray[6], 'priority', '2');
                XMLDOMManagement.AddElement(NodeArray[5], 'note', XliffAllTranslation."Note Xliff", '', NodeArray[6]);
                XMLDOMManagement.AddAttribute(NodeArray[6], 'from', 'Xliff Generator');
                XMLDOMManagement.AddAttribute(NodeArray[6], 'annotates', 'general');
                XMLDOMManagement.AddAttribute(NodeArray[6], 'priority', '3');
            until XliffAllTranslation.Next() = 0;
        end;
    end;
}
