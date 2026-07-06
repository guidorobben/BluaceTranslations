codeunit 83757 "Xliff Import/Export Excel TLS"
{
    Permissions =
        tabledata "Excel Buffer" = RID,
        tabledata "Xliff All Translation TLS" = RIM,
        tabledata "Xliff Origin TLS" = R;

    var
        GlobalExcelBuffer: Record "Excel Buffer";

    procedure ImportFromExcel(var ExcelBuffer: Record "Excel Buffer" temporary)
    var
        XliffOrigin: Record "Xliff Origin TLS";
        CryptographyManagement: Codeunit "Cryptography Management";
        XliffOriginHelper: Codeunit "Xliff Origin Helper TLS";
        StatusDialog: Dialog;
        Counter: Integer;
        CounterTotal: Integer;
        HeaderIndex: Integer;
        PreviousRow: Integer;
        ImportprogressLbl: Label 'Importing Translations @1@@@@@@@@@@';
        CellValueAsText: Text;
        HeaderCaption: array[3] of Text;
        KeyHash: Text;
        // Caption2: Text;
        // Caption3: Text;
        DEUValue, ENUValue, NLDValue : Text[2048];
        KeyValue: Text[2048];
    begin
        // Import BV Sourcefile from Excel to tabel AllTranslations
        // Excelfile is already imported in Excel Buffer tabel.

        XliffOriginHelper.AddOrigin(XliffOrigin.Bluace());

        GetExcelHeaders(ExcelBuffer, HeaderCaption); //, Caption2, Caption3);

        ExcelBuffer.SetFilter("Row No.", '>1');
        PreviousRow := 0;

        StatusDialog.Open(ImportprogressLbl);
        Counter := 0;

        if ExcelBuffer.FindSet() then begin
            CounterTotal := ExcelBuffer.Count();

            repeat

                Counter += 1;
                StatusDialog.Update(1, Round(Counter * (9999 / CounterTotal), 1, '='));

                KeyHash := KeyHash;
                // Before processing a new row, Add current row to BV Translations
                if (ExcelBuffer."Row No." > PreviousRow) and (PreviousRow > 0) then
                    AddBluaceSourceToTranslations(KeyValue, KeyHash, ENUValue, NLDValue, DEUValue);

                PreviousRow := ExcelBuffer."Row No.";

                //Columno: 1   2           3
                //         Key Caption ENU             (Column 2 Header = 'ENU')
                //         Key Caption NLD             (Column 2 Header = 'NLD')
                //         Key Caption ENU Caption NLD (Column 2 Header = 'ENU', Column 3 Header = 'NLD')
                HeaderIndex := ExcelBuffer."Column No.";
                // CellValueAsText := ExcelBuffer."Cell Value as Text TLS"; //TODO Fix
                CellValueAsText := ExcelBuffer."Cell Value as Text";

                case HeaderIndex of
                    1:
                        begin
                            // Key
                            KeyValue := CellValueAsText;
                            KeyHash := CryptographyManagement.GenerateHash(KeyValue, 4);
                            ENUValue := '';
                            NLDValue := '';
                            DEUValue := '';
                        end;
                    2 .. 10:
                        // Caption
                        // if ExcelBuffer."Cell Value as Text TLS" <> '' then begin //TODO Fix
                        if CellValueAsText <> '' then begin
                            if HeaderCaption[HeaderIndex - 1] = 'ENU' then
                                ENUValue := CellValueAsText;
                            if HeaderCaption[HeaderIndex - 1] = 'NLD' then
                                NLDValue := CellValueAsText;
                            if HeaderCaption[HeaderIndex - 1] = 'DEU' then
                                NLDValue := CellValueAsText;
                        end;
                // 3:
                //     // Caption
                //     if ExcelBuffer."Cell Value as Text" <> '' then
                //         NLDValue := ExcelBuffer."Cell Value as Text";
                end;

            until ExcelBuffer.Next() = 0;

            // Add last row to BV Translations
            if KeyValue <> '' then
                AddBluaceSourceToTranslations(KeyValue, KeyHash, ENUValue, NLDValue, DEUValue);
        end;

        ExcelBuffer.DeleteAll(false);

        StatusDialog.Close();
    end;

    procedure ExportToExcel()
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        StatusDialog: Dialog;
        intTeller: Integer;
        intTotaal: Integer;
        RowNo_lint: Integer;
        ExportProgressTxt: Label 'Exporting Bluace Source @1@@@@@@@@@@';
    begin
        // Copy data from BV Translations to Excelbuffer
        XliffAllTranslation.SetFilter(Origin, '%1|%2', XliffOrigin.Bluace(), XliffOrigin.BouwVision());
        if not XliffAllTranslation.FindSet() then
            exit;

        //BLCAllTranslationsXliff.SETFILTER(Key, 'Object Norm');

        StatusDialog.Open(ExportProgressTxt);
        intTeller := 0;
        intTotaal := XliffAllTranslation.Count();

        Clear(GlobalExcelBuffer);
        GlobalExcelBuffer.DeleteAll(false);

        RowNo_lint := 1;

        EnterCell(RowNo_lint, 1, 'Key');
        EnterCell(RowNo_lint, 2, 'ENU');
        EnterCell(RowNo_lint, 3, 'NLD');
        EnterCell(RowNo_lint, 4, 'DEU');

        repeat
            intTeller += 1;
            StatusDialog.Update(1, Round(intTeller * (9999 / intTotaal), 1, '='));

            RowNo_lint += 1;
            EnterCell(RowNo_lint, 1, CopyStr(XliffAllTranslation.Key, 1, 2048));
            EnterCell(RowNo_lint, 2, CopyStr(XliffAllTranslation."Caption ENU", 1, 2048));
            EnterCell(RowNo_lint, 3, CopyStr(XliffAllTranslation."Caption NLD", 1, 2048));
            EnterCell(RowNo_lint, 4, CopyStr(XliffAllTranslation."Caption DEU", 1, 2048));

        //BVTranslations_lrec."New Caption" := FALSE;
        //BVTranslations_lrec.MODIFY;

        until XliffAllTranslation.Next() = 0;

        StatusDialog.Close();
    end;

    local procedure GetExcelHeaders(var ExcelBuffer: Record "Excel Buffer" temporary; var HeaderCaption: array[3] of Text) //var Caption1: Text; var Caption2: Text; var Caption3: Text)
    begin
        ExcelBuffer.SetFilter("Row No.", '1');

        if ExcelBuffer.FindSet() then
            repeat

                case ExcelBuffer."Column No." of
                    2:
                        // Caption ENU
                        if ExcelBuffer."Cell Value as Text" <> '' then
                            HeaderCaption[1] := ExcelBuffer."Cell Value as Text";
                    3:
                        // Caption NLD
                        if ExcelBuffer."Cell Value as Text" <> '' then
                            HeaderCaption[2] := ExcelBuffer."Cell Value as Text";
                    4:
                        // Caption DEU
                        if ExcelBuffer."Cell Value as Text" <> '' then
                            HeaderCaption[3] := ExcelBuffer."Cell Value as Text";
                end;
            until ExcelBuffer.Next() = 0;
    end;

    //Deze zit al in een andere codeunit
    local procedure AddBluaceSourceToTranslations(KeyValue: Text[2048]; KeyHash: Code[128]; ENUValue: Text[2048]; NLDValue: Text[2048]; DEUValue: Text[2048])
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
        XliffOrigin: Record "Xliff Origin TLS";
        Origin: Text[100];
    begin
        // Add data from BVSource-Excel to BV Translations
        Clear(XliffAllTranslation);
        XliffAllTranslation.Reset();
        XliffAllTranslation.Init();

        Origin := XliffOrigin.Bluace();
        if IsNewValue(Origin, KeyHash) then begin
            XliffAllTranslation.HashCode := KeyHash;
            XliffAllTranslation."trans-unit id" := '';
            XliffAllTranslation."Note Xliff" := '';
            XliffAllTranslation."Line No." := GetNextLineNo(Origin) + 1;
            XliffAllTranslation.Key := KeyValue;
            XliffAllTranslation.Origin := Origin;
            XliffAllTranslation.Validate("Caption ENU", ENUValue);
            XliffAllTranslation.Validate("Caption NLD", NLDValue);
            XliffAllTranslation.Validate("Caption DEU", DEUValue);
            XliffAllTranslation.Insert(true);
        end else begin
            XliffAllTranslation.SetRange(HashCode, KeyHash);
            XliffAllTranslation.SetRange(Origin, Origin);
            if XliffAllTranslation.FindFirst() then begin
                XliffAllTranslation.Origin := Origin;
                if (ENUValue <> '') then
                    XliffAllTranslation.Validate("Caption ENU", ENUValue);

                if (NLDValue <> '') then
                    XliffAllTranslation.Validate("Caption NLD", NLDValue);

                if DEUValue <> '' then
                    XliffAllTranslation.Validate("Caption DEU", DEUValue);

                XliffAllTranslation.Modify(true);
            end;
        end;
    end;

    procedure IsNewValue(Origin: Text[100]; HashCode: Text[128]): Boolean
    var
        XliffAllTranslations: Record "Xliff All Translation TLS";
    begin
        // check to see if it is new data.
        XliffAllTranslations.SetRange(HashCode, HashCode);
        XliffAllTranslations.SetRange(Origin, Origin);

        if XliffAllTranslations.IsEmpty() then
            exit(true);

        exit(false);
    end;

    local procedure GetNextLineNo(Origin_ptxt: Text[100]): Integer
    var
        XliffAllTranslation: Record "Xliff All Translation TLS";
    begin
        XliffAllTranslation.SetRange(Origin, Origin_ptxt);
        if XliffAllTranslation.FindLast() then
            exit(XliffAllTranslation."Line No.")
        else
            exit(0);
    end;

    local procedure EnterCell(RowNo: Integer; ColumnNo: Integer; CellValue: Text[2084])
    begin
        GlobalExcelBuffer.Init();
        GlobalExcelBuffer.Validate("Row No.", RowNo);
        GlobalExcelBuffer.Validate("Column No.", ColumnNo);
        GlobalExcelBuffer."Cell Value as Text" := CopyStr(CellValue, 1, 250);
        GlobalExcelBuffer.Formula := '';
        GlobalExcelBuffer.Bold := false;
        GlobalExcelBuffer.Italic := false;
        GlobalExcelBuffer.Underline := false;
        GlobalExcelBuffer.NumberFormat := '';
        //ExcelBuf_grec."Cell Type" := ExcelBuffer_grec."Cell Type"::Text;
        GlobalExcelBuffer.Insert(false);
    end;

}
