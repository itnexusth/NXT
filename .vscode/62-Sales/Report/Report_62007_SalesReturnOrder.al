report 62007 "NXT Sales Return Order"
{
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62007_SalesReturnOrder.rdl';
    PreviewMode = PrintLayout;
    UseRequestPage = false;
    UseSystemPrinter = true;
    Caption = 'Sales Return Order';

    dataset
    {
        dataitem(CopyLoop; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem("Sales Header"; "Sales Header")
            {
                column(CompanyInfoPicture; CompanyInfo.Picture) { }
                column(CompText1; CompText[1]) { }
                column(CompText2; CompText[2]) { }
                column(CompText3; CompText[3]) { }
                column(CompText4; CompText[4]) { }
                column(CompText5; CompText[5]) { }
                column(CompText6; CompText[6]) { }
                column(CompText7; CompText[7]) { }
                column(CompText8; CompText[8]) { }
                column(CustText1; CustText[1]) { }
                column(CustText2; CustText[2]) { }
                column(CustText3; CustText[3]) { }
                column(CustText4; CustText[4]) { }
                column(CustText5; CustText[5]) { }
                column(CustText6; CustText[6]) { }
                column(CustText9; CustText[9]) { }
                column(CustText10; CustText[10]) { }
                column(No_SalesHeader; "Sales Header"."No.") { }
                column(DocumentDate_SalesHeader; Format("Sales Header"."Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(ShipmentDate_SalesHeader; "Sales Header"."Shipment Date") { }
                column(DueDate_SalesHeader; "Sales Header"."Due Date") { }
                column(var_PaymentermDesc; var_PaymentermDesc) { }
                column(QuoteNo_SalesHeader; var_SONo) { }
                column(CurrencyCode; CurrencyCode) { }
                column(CurrencyRate; CurrencyRate) { }
                column(SalesComment1; SalesComment[1]) { }
                column(SalesComment2; SalesComment[2]) { }
                column(SalesComment3; SalesComment[3]) { }
                column(SalesComment4; SalesComment[4]) { }
                column(SalesComment5; SalesComment[5]) { }
                column(SalesHeader_Posting_Description; ReturnReasonDescFirstLine) { }
                column(External_Document_No; "External Document No.") { }
                column(SalesHeader_SalesPersonName; RecSalesperson.Name) { }
                column(PrintUSERID; CodeUnitFunctionII."BWK GetNameUSERID"("BWK Create By")) { }
                column(SplitDate_1; SplitDate[1]) { }
                column(SplitDate_2; SplitDate[2]) { }
                column(SplitDate_3; SplitDate[3]) { }
                column(VarDescription; VarDescription) { }
                column(ShowQR; ShowQR) { }//By Lek Add QR Code
                column(QRCode; QRCode) { }//By Lek Add QR Code
                column(IsoNo; IsoNo) { } //By MT iso
                column(ShowCurrency; ShowCurrency) { }
                column(PageType; PageType) { } //Customize insert 20230331 ASB2303-0421 by MT
                column(ReasonDesc; ReasonDesc) { }//Insert 20240820 by NM for ASB2408-0305

                dataitem("Sales Line"; "Sales Line")
                {
                    DataItemLink = "Document Type" = FIELD("Document Type"),
                               "Document No." = FIELD("No.");
                    DataItemTableView = SORTING("Document Type", "Document No.", "Line No.")
                                    ORDER(Ascending);
                    column(No_SalesLine; "Sales Line"."No.")
                    {
                    }
                    column(Description_SalesLine; "Sales Line".Description)
                    {
                    }
                    column(Description2_SalesLine; "Sales Line"."Description 2")
                    {
                    }
                    column(UnitofMeasure_SalesLine; "Sales Line"."Unit of Measure")
                    {
                    }
                    column(Quantity_SalesLine; "Sales Line".Quantity)
                    {
                    }
                    column(UnitPrice_SalesLine; "Sales Line"."Unit Price")
                    {
                    }
                    column(LineDiscountAmount_SalesLine; "Sales Line"."Line Discount Amount")
                    {
                    }
                    column(LineAmount_SalesLine; "Sales Line"."Line Amount")
                    {
                    }
                    column(TotalAmt1; TotalAmt[1])
                    {
                    }
                    column(TotalAmt2; TotalAmt[2])
                    {
                    }
                    column(TotalAmt3; TotalAmt[3])
                    {
                    }
                    column(TotalAmt4; TotalAmt[4])
                    {
                    }
                    column(TotalAmt5; TotalAmt[5])
                    {
                    }
                    column(var_GrandTotalAmtTH; var_GrandTotalAmtTH)
                    {
                    }
                    column(VATText; VATText)
                    {
                    }
                    column(var_LineNo; var_LineNo)
                    {
                    }
                    column(Lineno; "Line No.") { }
                    column(RowNo; RowNo) { }
                    column(NXT_Return_Case; "NXT Return Case") { }
                    dataitem("Reservation Entry"; "Reservation Entry")
                    {
                        DataItemTableView = sorting("Entry No.");
                        DataItemLinkReference = "Sales Line";
                        DataItemLink = "Source ID" = field("Document No."), "Source Ref. No." = field("Line No.");
                        column(LotSeriesNo; LotSeriesNo) { }
                        column(Tracking_Lot_No_; "Lot No.") { }
                        column(Tracking_Serial_No_; "Serial No.") { }
                        column(ver_SerialNo; ver_SerialNo) { }
                        column(ver_LotNo; ver_LotNo) { }
                        column(ver_ExpireDate; ver_ExpireDate) { }

                        column(Reservation_Quantity; Quantity) { }
                        column(Reservation_Location_Code; "Location Code") { }
                        column(Expiration_Date; format("Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                        trigger OnAfterGetRecord()
                        begin
                            // LotSeriesNo := '';
                            // if "Lot No." <> '' then
                            //     LotSeriesNo := "Lot No."
                            // else
                            //     LotSeriesNo := "Serial No.";

                            // if LotSeriesNo = '' then
                            //     CurrReport.Skip();

                            if "Expiration Date" = 0D then
                                ver_ExpireDate := ' ' else
                                ver_ExpireDate := 'Expire Date : ';

                            if "Lot No." = '' then
                                ver_LotNo := ' ' else
                                ver_LotNo := 'Lot No. : ';

                            if "Serial No." = '' then
                                ver_SerialNo := '' else
                                ver_SerialNo := 'Serial No. : ';

                        end;
                    }

                    trigger OnAfterGetRecord()
                    var
                        RecSaleLine: Record "Sales Line";
                    begin
                        IF "Sales Line"."No." <> '' THEN begin
                            var_LineNo += 1;
                            RowNo += 1;
                        end;
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    //20201116 By Louis
                    RecSaleLine: Record "Sales Line";
                    RecReturnReason: Record "Return Reason";
                    NewDate: Date;

                    lrecSalesLine: Record "Sales Line";
                    lrecSalesShipmentHeader: record "Sales Shipment Header";
                    ShipmentNo: code[20];

                    LSalesLine: Record "Sales Line";
                    LDocNo: Text;
                    lSalesLineFindItem: Record "Sales Line";


                begin

                    CodeUnitFunction."BWK CompanyinformationByVat"(CompText, "VAT Bus. Posting Group", false);
                    CodeUnitFunction."BWK SalesInformation2"("Document Type", "No.", CustText, 0);
                    CodeUnitFunction."BWK SalesInformation2"("Document Type", "No.", ShipText, 2);
                    CodeUnitFunctionII."BWK GetSalesComment"("Document Type", "No.", 0, SalesComment);
                    CodeUnitFunctionII."BWK SalesStatistic"("Document Type", "No.", TotalAmt, VATText);

                    IF "Payment Terms Code" <> '' THEN BEGIN
                        PaymentTerms.GET("Payment Terms Code");
                        var_PaymentermDesc := PaymentTerms.Description;
                    END;

                    IF ("Currency Code" <> '') THEN
                        CurrencyCode := "Currency Code";
                    IF CurrencyCode = '' THEN
                        CurrencyCode := 'THB';

                    IF (CurrencyRate = 0) AND ("Currency Factor" <> 0) THEN
                        CurrencyRate := 1 / "Currency Factor"
                    ELSE
                        IF (CurrencyRate = 0) THEN
                            CurrencyRate := 1;

                    IF (CurrencyCode = 'THB') THEN
                        var_GrandTotalAmtTH := CodeUnitFunction."BWK NumberThaiToText"(TotalAmt[5])
                    ELSE
                        var_GrandTotalAmtTH := CodeUnitFunction."BWK NumberEngToText"(TotalAmt[5], CurrencyCode);
                    //20201116 By Louis
                    // Get Return Reason From First Line
                    ReturnReasonDescFirstLine := '';
                    RecSaleLine.Reset();
                    RecSaleLine.SetFilter("Document Type", '%1', "Sales Header"."Document Type");
                    RecSaleLine.SetFilter("Sell-to Customer No.", '%1', "Sales Header"."Sell-to Customer No.");
                    RecSaleLine.SetFilter("Document No.", '%1', "Sales Header"."No.");
                    if RecSaleLine.FindFirst() then begin
                        RecReturnReason.Reset();
                        if RecReturnReason.Get(RecSaleLine."Return Reason Code") then begin
                            ReturnReasonDescFirstLine := RecReturnReason.Description;
                        end;
                    end;
                    // Get Person Description
                    IF NOT RecSalesperson.GET("Salesperson Code") then
                        RecSalesperson.Init();

                    if SplitDate[1] = '' then begin
                        NewDate := DT2Date("BWK Create DateTime");
                        CodeUnitFunctionII."BWK SplitDatePrintDocument"(NewDate, SplitDate)
                    end;

                    //## Get SO No. from Posted Sale Shipment
                    Clear(var_SONo);
                    lrecSalesLine.Reset();
                    lrecSalesLine.SetFilter("Document Type", '%1', "Sales Header"."Document Type");
                    lrecSalesLine.SetFilter("Document No.", '%1', "Sales Header"."No.");
                    lrecSalesLine.SetFilter(Description, '%1|%2', '*Shipment No.*', '*Shpt. No.*');
                    if lrecSalesLine.FindFirst() then begin
                        if StrPos(lrecSalesLine.Description, 'Shipment No. ') <> 0 then begin
                            ShipmentNo := CopyStr(lrecSalesLine.Description, 14, 50);
                            ShipmentNo := CopyStr(ShipmentNo, 1, StrPos(ShipmentNo, ':') - 1);
                            If lrecSalesShipmentHeader.Get(ShipmentNo) then begin
                                var_SONo := lrecSalesShipmentHeader."Order No.";
                            end;
                        end
                        else begin
                            if StrPos(lrecSalesLine.Description, 'Shpt. No.') <> 0 then begin
                                ShipmentNo := CopyStr(lrecSalesLine.Description, StrPos(lrecSalesLine.Description, 'Shpt. No.') + 10, 50);
                                ShipmentNo := CopyStr(ShipmentNo, 1, StrPos(ShipmentNo, ':') - 1);
                                If lrecSalesShipmentHeader.Get(ShipmentNo) then begin
                                    var_SONo := lrecSalesShipmentHeader."Order No.";
                                end;
                            end
                        end;
                    end;
                    //End ## Get SO No. from Posted Sale Shipment
                    LDocNo := Format("Sales Header"."No.");
                    //QRCode := CodeUnitFunction.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20
                    // GenQRInReport.DoGenerateBarcode(LDocNo, 5, TempB);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                    if ShowQR then//Insert 20240518 by NM for control show qr
                        QRCode := CodeUnitFunction.CreateBarcodeNew(LDocNo);//Insert 20240507 by NM for new url QR Code
                    //By Mt 14/10/22
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Sales Return Order ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Sales Return Order ISO";


                    //Insert 20240820 by NM for ASB2408-0305 >>>
                    Clear(ReasonDesc);
                    if ReasonCode.Get("Sales Header"."Reason Code") then
                        ReasonDesc := ReasonCode.Description;
                    //Insert 20240820 by NM for ASB2408-0305 <<<
                end;

            }
            trigger OnPreDataItem()
            begin
                RowNo := 0;

                if PaperType = PaperType::" " then begin
                    NoOfCopy := 1;
                end;

                if PaperType = PaperType::"ต้นฉบับและสำเนา" then begin
                    NoOfCopy := 2;
                end;

                IF NoOfCopy = 0 THEN
                    NoOfCopy := 1;

                SETFILTER(Number, '1..%1', NoOfCopy);
            end;

            trigger OnAfterGetRecord()
            begin
                IF Number = 1 THEN BEGIN
                    CaptionPaperTypeText := 'ต้นฉบับ';
                    CaptionPaperTypeTextEng := '/ORIGINAL';
                END;

                IF Number = 2 THEN BEGIN
                    CaptionPaperTypeText := 'สำเนา';
                    CaptionPaperTypeTextEng := '/COPY';
                END;

                Clear(RowNo);
                //Message(CaptionPaperTypeText);
            end;
        }
    }
    //By Lek Add QR Code
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ShowQR; ShowQR)
                {
                    ApplicationArea = All;
                    Caption = 'Show QR Code';
                }
                field(ShowCurrency; ShowCurrency) //BW MT ASB2211-0427-----
                {
                    ApplicationArea = All;
                    Caption = 'Show Currency';
                }
                // field(PageType; PageType) //Customize insert 20230331 by MT for ASB2303-0421
                // {
                //     ApplicationArea = All;
                //     OptionCaption = ' , ต้นฉบับ, สำเนา';
                // }
                field(PaperType; PaperType)
                {
                    ApplicationArea = All;
                    Caption = 'Paper Type';
                }
            }

        }
    }
    //End By Lek Add QR Code
    trigger OnInitReport()
    begin
        CodeUnitFunction."BWK CompanyInformation"(CompText, FALSE);
        CompanyInfo.CALCFIELDS(Picture);
    end;


    var
        CompanyInfo: Record "Company Information";
        CodeUnitFunction: Codeunit "BWK Function Center";
        CodeUnitFunctionII: Codeunit "BWK Function Center II";
        DimensionSetEntry: Record "Dimension Set Entry";
        CompText: array[10] of Text[250];
        CustText: array[10] of Text[250];
        ShipText: array[10] of Text[250];
        SalesComment: array[100] of Text[250];
        LineNo: Integer;
        VATText: Text[30];
        TotalAmt: array[100] of Decimal;
        var_GrandTotalAmtTH: Text[250];
        var_PaymentermDesc: Code[20];
        PaymentTerms: Record "Payment Terms";
        CurrencyCode: Code[10];
        CurrencyRate: Decimal;
        var_LineNo: Integer;
        ReturnReasonDescFirstLine: text[250];
        RecSalesperson: Record "Salesperson/Purchaser";
        SplitDate: array[3] of Text[5];
        LotSeriesNo: Code[30];
        ver_ExpireDate: Text;
        ver_SerialNo: Text;
        ver_LotNo: Text;

        var_SONo: code[20];
        VarDescription: text;
        lrSalesLine: Record "Sales Line";
        lnRunNo, lnCommentRunNo, lnDepositRunNo : Integer;
        QRCode: Text;//By Lek Add QR Code
        ShowQR: Boolean;//By Lek Add QR Code
        GenQRInReport: Codeunit "BWK Gen. QR Code Report";//By Lek Add QR Code
                                                          // TempB: Record TempBlob;//By Lek Add QR Code
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        ShowCurrency: Boolean;
        PageType: Option " ","ต้นฉบับ/Original","สำเนา/Copy";
        PaperType: Option " ","ต้นฉบับและสำเนา";
        NoOfCopy: Integer;
        RowNo: Integer;
        //Insert 20240820 by NM for ASB2408-0305 >>>
        ReasonCode: Record "Reason Code";
        ReasonDesc: Text[100];
        //Insert 20240820 by NM for ASB2408-0305 <<<
        CaptionPaperTypeText: Text[50];
        CaptionPaperTypeTextEng: Text[50];
}

