codeunit 83753 "Xliff Import Xliff Meth. TLS"
{
    Permissions =
        tabledata "Xliff All Translation TLS" = RIMD,
        tabledata "Xliff Unique Translation TLS" = RD,
        tabledata "XML Buffer" = R;

    var
        TempXmlBuffer: array[4] of Record "XML Buffer" temporary;
        CryptographyManagement: Codeunit "Cryptography Management";
        OriginExists: Boolean;
        HashKey: Code[128];
        StatusDialog: Dialog;
        ImportXliffLbl: Label 'Translation #1##################### @2@@@@@@@@@@', Comment = '%1=progress, %2=Count';
        SourceValue: Text;
        DocumentElement: XmlNode;

    procedure ImportFromXLiff(XMLFileName: Text; var XMLFileInStream: InStream; IsGFile: Boolean; SkipAskForDelete: Boolean) Origin: Text[100]
    var
        ConfirmManagement: Codeunit "Confirm Management";
        XliffOriginHelper: Codeunit "Xliff Origin Helper TLS";
        DeleteOriginTxt: Label 'The Xliff file for %1 has been imported already. Do you want to remove the old entries?', Comment = '%1=Origin';
        Target: Text[100];
    begin
        // Import XLiff file (XML-document)
        StatusDialog.Open(ImportXliffLbl);

        // Load XML        
        OpenFile(XMLFileInStream);

        Origin := TempXmlBuffer[1].SelectSingleNode('/xliff/file/@original', TempXmlBuffer[2]);
        OriginExists := XliffOriginHelper.AddOrigin(Origin);
        if OriginExists then
            if ConfirmManagement.GetResponse(StrSubstNo(DeleteOriginTxt, Origin), true) then
                DeleteLines(Origin);

        // Result := Origin;
        Target := TempXmlBuffer[1].SelectSingleNode('/xliff/file/@target-language', TempXmlBuffer[2]);

        // Browse through translations
        ProcessTranslations(Target, Origin);
    end;

    local procedure OpenFile(var XMLFileInStream: InStream)
    var
        InvalidFileErr: Label 'File is not valid: Name=%1', Comment = '%1=Name';
    begin
        TempXmlBuffer[1].LoadFromStream(XMLFileInStream);
        // Page.RunModal(Page::"XML Buffer TLS", TempXmlBuffer[1]);
        // Error('stop');
        // exit;
        //XmlDocument.ReadFrom(XMLFileInStream, XmlDoc);

        //InitializeXmlNamespaceManager('*', 'urn:oasis:names:tc:xliff:document:1.2');

        // XmlDoc.GetRoot(DocumentElement);
        //  xmldoc.GetDocument(DocumentElement
        TempXmlBuffer[1].SelectSingleNode('/xliff', TempXmlBuffer[2]);
        if not (TempXmlBuffer[2].Name = 'xliff') then //, ':xliff']) then
            Error(InvalidFileErr, Format(DocumentElement.AsXmlElement().Name()));
    end;

    local procedure ProcessTranslations(Target: Text[100]; Origin: Text[100])
    var
        TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary;
        // StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
        starttime: Time;
    begin
        // NodeList := 
        //XmlDoc.SelectNodes('//trans-unit', NodeList);
        TempXmlBuffer[1].SelectNodes('/xliff/file/body/group/trans-unit', TempXmlBuffer[2]);
        CounterTotal := TempXmlBuffer[2].Count();

        starttime := Time();
        TempXmlBuffer[2].SetCurrentKey(Path);
        if TempXmlBuffer[2].FindSet() then
            repeat
                Clear(TempXliffAllTranslation);
                Counter += 1;

                if (Counter mod 62) = 0 then begin
                    StatusDialog.Update(1, Format(Counter) + '/' + Format(CounterTotal));
                    StatusDialog.Update(2, Round(Counter * (9999 / CounterTotal), 1, '='));
                end;


                // transunitID := TempXmlBuffer[2].GetAttribute('id', TempXmlBuffer[3]);
                TempXliffAllTranslation."trans-unit id" := TempXmlBuffer[2].GetAttribute('id', TempXmlBuffer[3]);

                // alobjecttarget := TempXmlBuffer[2].GetAttribute('al-object-target', TempXmlBuffer[3]);
                TempXliffAllTranslation."al-object-target" := TempXmlBuffer[2].GetAttribute('al-object-target', TempXmlBuffer[3]);

                TempXliffAllTranslation.maxwidth := TempXmlBuffer[2].GetAttribute('maxwidth', TempXmlBuffer[3]);

                HashKey := '';
                SourceValue := '';

                TempXmlBuffer[2].GetChildElements(TempXmlBuffer[3]);
                if TempXmlBuffer[3].FindSet() then
                    repeat
                        ProcessNode(Target, TempXmlBuffer[3], TempXliffAllTranslation);
                    until TempXmlBuffer[3].Next() = 0;

                if HashKey <> '' then
                    AddXLiffToTranslations(Origin, TempXliffAllTranslation);
            until TempXmlBuffer[2].Next() = 0;
        Message('klaar %1, %2', starttime, Time());
    end;

    local procedure AddXLiffToTranslations(Origin: Text[100]; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
    var
        XliffAllTranslations: Record "Xliff All Translation TLS";
    begin
        // Add data from XLiff to BV Translations
        XliffAllTranslations.SetCurrentKey(Origin, "trans-unit id");
        XliffAllTranslations.SetFilter("trans-unit id", TempXliffAllTranslation."trans-unit id");
        XliffAllTranslations.SetFilter(Origin, Origin);
        if not XliffAllTranslations.FindFirst() then begin
            Clear(XliffAllTranslations);
            XliffAllTranslations.Reset();
            XliffAllTranslations.Init();

            XliffAllTranslations."trans-unit id" := TempXliffAllTranslation."trans-unit id";
            XliffAllTranslations.HashCode := HashKey;
            XliffAllTranslations."Line No." := GetNextLineNo(Origin) + 1;
            XliffAllTranslations.Key := SourceValue;

            if TempXliffAllTranslation."Caption ENU" <> '' then
                XliffAllTranslations."Caption ENU" := TempXliffAllTranslation."Caption ENU";

            if TempXliffAllTranslation."Caption NLD" <> '' then
                XliffAllTranslations."Caption NLD" := TempXliffAllTranslation."Caption NLD";

            if TempXliffAllTranslation."Caption DEU" <> '' then
                XliffAllTranslations."Caption DEU" := TempXliffAllTranslation."Caption DEU";

            XliffAllTranslations.Origin := Origin;
            XliffAllTranslations."Note Xliff" := TempXliffAllTranslation."Note Xliff";
            XliffAllTranslations."al-object-target" := TempXliffAllTranslation."al-object-target";
            XliffAllTranslations."Node Developer" := TempXliffAllTranslation."Node Developer";
            //AllTranslations."Version BC" := Version_gtxt;
            XliffAllTranslations.Property := TempXliffAllTranslation.Property;
            XliffAllTranslations."Property Sub Type" := TempXliffAllTranslation."Property Sub Type";
            XliffAllTranslations.TestField(Origin);
            XliffAllTranslations.Insert(false);
        end else begin
            if TempXliffAllTranslation."Caption ENU" <> '' then
                XliffAllTranslations."Caption ENU" := TempXliffAllTranslation."Caption ENU";

            if TempXliffAllTranslation."Caption NLD" <> '' then
                XliffAllTranslations."Caption NLD" := TempXliffAllTranslation."Caption NLD";

            if TempXliffAllTranslation."Caption DEU" <> '' then
                XliffAllTranslations."Caption DEU" := TempXliffAllTranslation."Caption DEU";

            //AllTranslations."Version BC" := Version_gtxt;
            XliffAllTranslations.Property := TempXliffAllTranslation.Property;
            XliffAllTranslations."Property Sub Type" := TempXliffAllTranslation."Property Sub Type";
            XliffAllTranslations.Modify(false);
        end;
    end;

    local procedure ProcessNode(Target: Text[100]; XMLBuffer: Record "XML Buffer"; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
    var
        FromText: Text;
        XliffDescription: Text;
        PropertySubTypeText: Text[10];
        // XmlAttr: XmlAttribute;
        // XmlAttrColl: XmlAttributeCollection;
        PropertyText: Text[100];
    begin
        // case Node.AsXmlElement().Name of
        case XMLBuffer.Name of
            // Key
            'source':
                begin
                    SourceValue := XMLBuffer.Value;// Node.AsXmlElement().InnerText;
                    //CaptionENU := Node2.InnerText;
                    HashKey := CryptographyManagement.GenerateHash(SourceValue, 4);
                    TempXliffAllTranslation.HashCode := CryptographyManagement.GenerateHash(SourceValue, 4);
                end;

            // Caption ENU or NLD
            'target':
                case Target of
                    'en-US':
                        TempXliffAllTranslation."Caption ENU" := XMLBuffer.Value;//Node.AsXmlElement().InnerText;
                    'nl-NL':
                        TempXliffAllTranslation."Caption NLD" := XMLBuffer.Value;//Node.AsXmlElement().InnerText;
                    'de-DE':
                        TempXliffAllTranslation."Caption DEU" := XMLBuffer.Value;//Node.AsXmlElement().InnerText;
                end;

            // Description
            'note':
                begin
                    //NodeText := Node2.InnerText;
                    FromText := XMLBuffer.GetAttribute('from', TempXmlBuffer[4]);

                    // XmlAttrColl := Node.AsXmlElement().Attributes;
                    // // xmlattr := 
                    // XmlAttrColl.Get('from', XmlAttr);
                    if FromText = 'Xliff Generator' then begin
                        XliffDescription := XMLBuffer.Value; // Node.AsXmlElement().InnerText;
                        GetPropertyFromText(XliffDescription, PropertyText, PropertyText);
                        TempXliffAllTranslation.Property := PropertyText;
                        TempXliffAllTranslation."Property Sub Type" := PropertySubTypeText;
                    end;

                    if FromText = 'Developer' then
                        TempXliffAllTranslation."Node Developer" := XMLBuffer.Value; //

                    // if Node.AsXmlElement().InnerText <> '' then begin
                    //     NodeDeveloper := Node.AsXmlElement().InnerText;
                    // end;
                end;
        end;
    end;

    local procedure DeleteLines(pOrigin: Text[100])
    var
        XliffAllTranslations: Record "Xliff All Translation TLS";
        XliffUniqueTranslations: Record "Xliff Unique Translation TLS";
        StatusDialog_ldlg: Dialog;
        DeletingXliffTxt: Label 'Deleting Xliff lines. One moment please.';
    begin
        StatusDialog_ldlg.Open(DeletingXliffTxt);

        XliffAllTranslations.SetRange(Origin, pOrigin);
        if XliffAllTranslations.FindSet() then
            XliffAllTranslations.DeleteAll(false);

        XliffUniqueTranslations.SetRange(Origin, pOrigin);
        if XliffUniqueTranslations.FindSet() then
            XliffUniqueTranslations.DeleteAll(false);

        StatusDialog_ldlg.Close();
    end;

    procedure GetPropertyFromText(XmlTextValue: Text; var PropertyText: Text[100]; var PropertySubTypeText: Text[10])
    var
        XliffAllTranslationHlp: Codeunit "Xliff All Translation Hlp TLS";
        I: Integer;
        SubType: Text[10];
    begin
        PropertyText := '';
        PropertySubTypeText := '';

        // BVFunctions.Get
        while StrPos(XmlTextValue, ' ') <> 0 do begin
            I := StrPos(XmlTextValue, ' ');
            XmlTextValue := CopyStr(XmlTextValue, I + 1);
        end;
        // Result := CopyStr(XmlTextValue, 1, MaxStrLen(Result));
        PropertyText := CopyStr(XmlTextValue, 1, MaxStrLen(PropertyText));

        if not (PropertyText in ['Caption', 'OptionCaption', 'ToolTip', 'AdditionalSearchTerms', 'InstructionalText']) then
            SubType := XliffAllTranslationHlp.RightStr(PropertyText, 3);
        case SubType of
            'Err', 'Msg', 'Txt', 'Qst', 'Lbl':
                begin
                    PropertyText := 'Label';
                    PropertySubTypeText := SubType;
                end;
        end;
    end;

    local procedure GetNextLineNo(pOrigin: Text[100]): Integer
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
    begin
        XliffAllTranslation.SetRange(Origin, pOrigin);
        if XliffAllTranslation.FindLast() then
            exit(XliffAllTranslation."Line No.")
        else
            exit(0);
    end;

    procedure NodeIsNull(var XMLNode: XmlNode): Boolean
    begin

        if XMLNode.IsXmlElement() then
            exit(XMLNode.AsXmlElement().IsEmpty());

        exit(true);
    end;

    // local procedure InitializeXmlNamespaceManager(Prefix: Text; Namespace: Text)
    // begin
    //     XmlNsMgr.NameTable(XmlDoc.NameTable); //*
    //     XmlNsMgr.AddNamespace(Prefix, Namespace);
    // end;
}
