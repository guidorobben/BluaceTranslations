// codeunit 83935 "Xliff Import Meth.2 TLS"
// {

//     var
//         HashKey_gcod: Code[128];
//         dlgStatus: Dialog;
//         // dlgStatus: Dialog;
//         ImportXLiffLbl: Label 'Translation #1##################### @2@@@@@@@@@@', comment = '%1=Name1, %2=Name2';
//         SourceValue: Text;
//         transunitID: Text[100];

//     procedure ImportFromXLiff(XMLFileName: Text; IsGFile: Boolean) ResultOrigin: Text[250]
//     var
//         XliffOriginHelper: Codeunit "Xliff Origin Helper TLS";
//         OriginExists: Boolean;
//         // dlgStatus: Dialog;
//         // IntTeller: Integer;
//         DeleteOriginQst: Label 'The Xliff file for %1 has been imported already. Do you want to remove the old entries?', comment = '%1=File';
//         Origin: Text[100];
//         TargetLanguage: Text[100];
//         xmlattr: XmlAttribute;
//         xmlattrcoll: XmlAttributeCollection;
//         XmlDoc: XmlDocument;
//         Node: XmlNode;
//     // xlifforo
//     begin
//         // Import XLiff file (XML-document)
//         dlgStatus.Open(ImportXLiffLbl);
//         // IntTeller := 0;

//         // Load XML
//         LoadXliffFile(XmlDoc, XMLFileName);

//         // Get XLiff data: source (Original), Language (Target-language)
//         XmlDoc.SelectSingleNode('xliff/file', Node);
//         if not NodeIsNull(Node) then begin
//             xmlattrcoll := Node.AsXmlElement().Attributes();
//             xmlattrcoll.Get('original', xmlattr);
//             if not AttributeIsNull(xmlattr) then begin
//                 Origin := xmlattr.Value;
//                 OriginExists := XliffOriginHelper.AddOrigin(Origin);
//                 if IsGFile then
//                     if OriginExists then
//                         if Confirm(StrSubstNo(DeleteOriginQst, Origin)) then
//                             DeleteLines(Origin);
//                 ResultOrigin := Origin;
//             end;
//             xmlattrcoll.Get('target-language', xmlattr);
//             if not AttributeIsNull(xmlattr) then
//                 TargetLanguage := xmlattr.Value;
//         end;

//         // Browse through translations
//         ProcessTranslations(XmlDoc, TargetLanguage, Origin);
//     end;

//     local procedure LoadXliffFile(var XMLDoc: XmlDocument; XMLFileName: Text)
//     var
//     // XMLFile: File;
//     // XliffInstream: InStream;
//     begin
//         XMLDoc := XMLDoc;
//         XMLFileName := XMLFileName;
//         // XMLFile.OPEN(XMLFileName);
//         // XMLFile.CREATEINSTREAM(XliffInstream);

//         // XMLDoc := XMLDoc.XmlDocument;
//         // TextReader := TextReader.Create(XliffInstream);
//         // TextReader.Namespaces := false;
//         // XMLDoc.Load(TextReader);
//     end;

//     local procedure DeleteLines(Origin_ptxt: Text[100])
//     var
//         XliffAllTranslations: Record "Xliff All Translation TLS";
//         XliffUniqueTranslation: Record "Xliff Unique Translation TLS";
//         StatusDialog: Dialog;
//         DeletingXLiffLbl: Label 'Deleting Xliff lines. One moment please.';
//     begin
//         StatusDialog.Open(DeletingXLiffLbl);

//         XliffAllTranslations.SetRange(Origin, Origin_ptxt);
//         if XliffAllTranslations.FindSet() then
//             XliffAllTranslations.DeleteAll();

//         XliffUniqueTranslation.SetRange(Origin, Origin_ptxt);
//         if XliffUniqueTranslation.FindSet() then
//             XliffUniqueTranslation.DeleteAll(true);

//         StatusDialog.Close();
//     end;

//     local procedure ProcessTranslations(var XMLDoc: XmlDocument; TargetLanguage: Text[100]; Origin: Text[100])
//     var
//         TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary;
//         I: Integer;
//         IntTeller, IntTotaal : Integer;
//         XmlAttr, XmlAttrAL : XmlAttribute;
//         XmlAttrColl: XmlAttributeCollection;
//         Node, Node2 : XmlNode;
//         NodeList: XmlNodeList;
//     begin

//         XMLDoc.SelectNodes('//trans-unit', NodeList);
//         IntTotaal := NodeList.Count;

//         for I := 0 to NodeList.Count - 1 do begin
//             Clear(TempXliffAllTranslation);
//             IntTeller += 1;

//             TempXliffAllTranslation.Origin := Origin;

//             if (IntTeller mod 63) = 0 then begin
//                 dlgStatus.Update(1, Format(IntTeller) + '/' + Format(IntTotaal));
//                 dlgStatus.Update(2, Round(IntTeller * (9999 / IntTotaal), 1, '='));
//             end;

//             NodeList.Get(I, Node);
//             if Node.IsXmlElement then
//                 XmlAttrColl := Node.AsXmlElement().Attributes();
//             XmlAttrColl.Get('id', XmlAttr);
//             transunitID := XmlAttr.Value;
//             TempXliffAllTranslation."trans-unit id" := XmlAttr.Value;

//             //alobjecttarget := '';
//             XmlAttrColl.Get('al-object-target', XmlAttrAL);
//             if not AttributeIsNull(XmlAttrAL) then
//                 //alobjecttarget := xmlattrAL.Value;
//                 TempXliffAllTranslation."al-object-target" := XmlAttrAL.Value;
//         end;

//         HashKey_gcod := '';
//         SourceValue := '';
//         //CaptionENU := '';
//         //CaptionNLD := '';
//         //XliffDescription := '';
//         //NodeDeveloper := '';

//         ProcessNodes(TargetLanguage, Node2, TempXliffAllTranslation);
//         // NodeList2 := Node.AsXmlElement().GetChildNodes();
//         // for J := 0 to NodeList2.Count - 1 do begin
//         //     NodeList2.Get(J, Node2);
//         //     ProcessNode(TargetLanguage, Node2, TempXliffAllTranslation);
//         // end;

//         if HashKey_gcod <> '' then
//             AddXLiffToTranslations(Origin, TempXliffAllTranslation);
//     end;

//     local procedure ProcessNodes(TargetLanguage: Text[100]; var Node: XmlNode; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
//     var
//         I: Integer;
//         NodeList: XmlNodeList;
//         Node2: XmlNode;
//     begin
//         NodeList := Node.AsXmlElement().GetChildNodes();
//         for I := 0 to NodeList.Count - 1 do begin
//             NodeList.Get(I, Node2);
//             ProcessNode(TargetLanguage, Node2, TempXliffAllTranslation);
//         end;
//     end;

//     local procedure ProcessNode(TargetLanguage: Text[100]; var Node2: XmlNode; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
//     var
//         CryptographyManagement: Codeunit "Cryptography Management";
//         InnerText: Text;
//         PropertySubTypeText: Text[10];
//         PropertyText: Text[100];
//         xmlattr: XmlAttribute;
//         xmlattrcoll: XmlAttributeCollection;
//     begin
//         case Node2.AsXmlElement().Name of

//             // Key
//             'source':
//                 begin
//                     SourceValue := Node2.AsXmlElement().InnerText;
//                     //CaptionENU := Node2.InnerText;
//                     HashKey_gcod := CryptographyManagement.GenerateHash(SourceValue, 4);
//                     TempXliffAllTranslation.HashCode := HashKey_gcod; //CryptographyManagement.GenerateHash(SourceValue, 4);
//                 end;

//             // Caption ENU or NLD
//             'target':
//                 begin
//                     InnerText := Node2.AsXmlElement().InnerText;
//                     case TargetLanguage of
//                         'en-US':
//                             TempXliffAllTranslation."Caption ENU" := InnerText;
//                         'nl-NL':
//                             TempXliffAllTranslation."Caption NLD" := InnerText;
//                         'de-DE':
//                             TempXliffAllTranslation."Caption DEU" := InnerText;
//                     end;
//                 end;

//             // Description
//             'note':
//                 begin
//                     //NodeText := Node2.InnerText;
//                     xmlattrcoll := Node2.AsXmlElement().Attributes();
//                     xmlattrcoll.Get('from', xmlattr);
//                     if xmlattr.Value = 'Xliff Generator' then begin
//                         TempXliffAllTranslation."Note Xliff" := Node2.AsXmlElement().InnerText;
//                         GetPropertyFromText(TempXliffAllTranslation."Note Xliff", PropertyText, PropertySubTypeText);
//                         TempXliffAllTranslation.Property := PropertyText;
//                         TempXliffAllTranslation."Property Sub Type" := PropertySubTypeText;
//                     end;

//                     if xmlattr.Value = 'Developer' then
//                         SetNodeDeveloper(Node2, TempXliffAllTranslation);
//                 end;
//         end;
//     end;

//     local procedure SetNodeDeveloper(var Node: XmlNode; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
//     var
//         InnerText: Text;
//     begin
//         if Node.AsXmlElement().InnerText <> '' then begin
//             InnerText := Node.AsXmlElement().InnerText;
//             TempXliffAllTranslation."Node Developer" := InnerText;
//         end;
//     end;

//     local procedure AddXLiffToTranslations(Origin: Text[100]; var TempXliffAllTranslation: Record "Xliff All Translation TLS" temporary)
//     var
//         XliffAllTranslation: Record "Xliff All Translation TLS";
//     begin
//         // Add data from XLiff to BV Translations
//         XliffAllTranslation.SetCurrentKey("trans-unit id", Origin);
//         XliffAllTranslation.SetFilter("trans-unit id", transunitID);
//         XliffAllTranslation.SetFilter(Origin, Origin);
//         if not XliffAllTranslation.FindFirst() then begin
//             Clear(XliffAllTranslation);
//             XliffAllTranslation.Reset();
//             XliffAllTranslation.Init();

//             XliffAllTranslation."trans-unit id" := transunitID;
//             XliffAllTranslation.HashCode := HashKey_gcod;
//             XliffAllTranslation."Line No." := GetNextLineNo(Origin) + 1;
//             XliffAllTranslation.Key := SourceValue;

//             if TempXliffAllTranslation."Caption ENU" <> '' then
//                 XliffAllTranslation."Caption ENU" := TempXliffAllTranslation."Caption ENU";

//             if TempXliffAllTranslation."Caption NLD" <> '' then
//                 XliffAllTranslation."Caption NLD" := TempXliffAllTranslation."Caption NLD";

//             if TempXliffAllTranslation."Caption DEU" <> '' then
//                 XliffAllTranslation."Caption DEU" := TempXliffAllTranslation."Caption DEU";

//             XliffAllTranslation.Origin := Origin;
//             XliffAllTranslation."Note Xliff" := TempXliffAllTranslation."Note Xliff";
//             XliffAllTranslation."al-object-target" := TempXliffAllTranslation."al-object-target";
//             XliffAllTranslation."Node Developer" := TempXliffAllTranslation."Node Developer";
//             //AllTranslations."Version BC" := Version_gtxt;
//             XliffAllTranslation.Property := TempXliffAllTranslation.Property;
//             XliffAllTranslation."Property Sub Type" := TempXliffAllTranslation."Property Sub Type";
//             XliffAllTranslation."Source System Id" := CreateGuid();
//             XliffAllTranslation.Insert();
//         end else begin
//             if TempXliffAllTranslation."Caption ENU" <> '' then
//                 XliffAllTranslation."Caption ENU" := TempXliffAllTranslation."Caption ENU";

//             if TempXliffAllTranslation."Caption NLD" <> '' then
//                 XliffAllTranslation."Caption NLD" := TempXliffAllTranslation."Caption NLD";

//             if TempXliffAllTranslation."Caption DEU" <> '' then
//                 XliffAllTranslation."Caption DEU" := TempXliffAllTranslation."Caption DEU";

//             XliffAllTranslation.Property := TempXliffAllTranslation.Property;
//             XliffAllTranslation."Property Sub Type" := TempXliffAllTranslation."Property Sub Type";
//             XliffAllTranslation.Modify();
//         end;
//     end;

//     procedure GetPropertyFromText(XmlText: Text; var PropertyText: Text[100]; var PropertySubTypeText: Text[10])
//     var
//         BluaceFunctions: Codeunit "Bluace Functions TLS";
//         I: Integer;
//         SubType: Text[20];
//     begin
//         // BVFunctions.Get
//         PropertyText := '';
//         PropertySubTypeText := '';

//         while StrPos(XmlText, ' ') <> 0 do begin
//             I := StrPos(XmlText, ' ');
//             XmlText := CopyStr(XmlText, I + 1);
//         end;
//         PropertyText := CopyStr(XmlText, 1, MaxStrLen(PropertyText));

//         if not (PropertyText in ['Caption', 'OptionCaption', 'ToolTip', 'AdditionalSearchTerms', 'InstructionalText']) then begin
//             SubType := BluaceFunctions.RightStr(PropertyText, 3);
//             case SubType of
//                 'Err', 'Msg', 'Txt', 'Qst', 'Lbl':
//                     begin
//                         PropertyText := 'Label';
//                         PropertySubTypeText := SubType;
//                     end;
//             end;
//         end;
//     end;

//     local procedure GetNextLineNo(Origin_ptxt: Text[100]): Integer
//     var
//         XliffAllTranslation: Record "Xliff All Translation TLS";
//     begin
//         XliffAllTranslation.SetRange(Origin, Origin_ptxt);
//         if XliffAllTranslation.FindLast() then
//             exit(XliffAllTranslation."Line No.")
//         else
//             exit(0);
//     end;

//     procedure NodeIsNull(var _XMLNode: XmlNode): Boolean;
//     begin
//         if _XMLNode.IsXmlElement() then
//             exit(_XMLNode.AsXmlElement().IsEmpty());
//         exit(true);
//     end;

//     procedure AttributeIsNull(var _XMLAttribute: XmlAttribute): Boolean;
//     begin
//         if _XMLAttribute.AsXmlNode().IsXmlElement() then
//             exit(_XMLAttribute.AsXmlNode().AsXmlElement().IsEmpty());
//         exit(true);
//     end;
// }
