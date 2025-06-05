/// <summary>
/// Report BWK-Report Sales Inv Posted (ID 50049).
/// </summary>
report 62004 "NXT-Report Sales Inv Posted"
{
    Caption = 'NXT - Sales Invoice Domestic Preprint';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62004_PostedsalesInvoice.rdl';
    dataset
    {
        dataitem(CopyLoop; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem(SalesHeader; "Sales Invoice Header")
            {
                //Compay Information >>>>>>>>>>
                column(CaptionOptionEng; CaptionOptionEng) { }
                column(CaptionOptionThai; CaptionOptionThai) { }
                column(ComInfo_Name; RecVatBus."BWK Company Name (Thai)" + RecVatBus."BWK Company Name 2 (Thai)") { }
                column(ComInfo_Address; RecVatBus."BWK Company Name (Eng)" + ' ' + RecVatBus."BWK Company Name 2 (Eng)") { }
                column(ComInfo_PhoneNo; '') { }
                column(ComInfo_FaxNo; '') { }
                Column(ComInfo_VatRegis; RecVatBus."BWK VAT Registration No.") { }
                column(ComInfo_BranchName; BranchName) { }
                column(ComInfo_Picture; ComInfo.Picture) { }
                //Sales Header Data >>>>>>>>>>>>
                column(SalesHeader_No_; "No.") { }
                column(SalesHeader_Customer_No_; "Sell-to Customer No.") { }
                column(SalesHeader_Customer_Name; DocInfo[1]) { }
                column(SalesHeader_Sell_to_Address; DocInfo[2] + ' ' + DocInfo[3]) { }
                column(SalesHeader_Sell_to_Fax_Phone; DocInfo[4]) { }
                column(SalesHeader_Amount; Amount) { }
                column(SalesHeader_Amount_Including_VAT; "Amount Including VAT") { }
                column(SalesHeader_PaymentTermsCode; "Payment Terms Code") { }
                column(SalesHeader_PaymentMethodCode; "Payment Method Code") { }
                column(SalesHeader_ExternalDocumentNo; "External Document No.") { }
                column(SalesHeader_DocumentDate; Format("Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(SalesHeader_PostingDate; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(SalesHeader_Shipment_Date; Format("Shipment Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(SalesHeader_Requested_Delivery_Date; Format("Shipment Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(SalesHeader_Currency_Code; CurrencyCode) { }
                column(SalesHeader_PaymentTerms; RecPaymentTerms.Description) { }
                column(SalesHeader_ShipmentMethod; RecShipMethod.Description) { }
                column(SalesHeader_SalesPersonName; RecSalesperson.Name) { }
                column(SalesHeader_Due_Date; Format("Due Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(SalesHeader_Sell_to_Contact; DocInfo[5]) { }
                column(SalesHeader_CommentText_1; CommentText[1]) { }
                column(SalesHeader_CommentText_2; CommentText[2]) { }
                column(SalesHeader_CommentText_3; CommentText[3]) { }
                column(SalesHeader_CommentText_4; CommentText[4]) { }
                column(SalesHeader_CommentText_5; CommentText[5]) { }
                column(SalesHeader_BranchName; BranchName) { }
                column(SalesStat_1; SalesStat[1]) { }
                column(SalesStat_2; SalesStat[2]) { }
                column(SalesStat_3; SalesStat[3]) { }
                column(SalesStat_4; SalesStat[4]) { }
                column(SalesStat_5; SalesStat[5]) { }
                column(VatText; VatText) { }
                column(AmountText; AmountText) { }
                column(ComInfo_Text_1; ComInfo_Text[1]) { }
                column(ComInfo_Text_2; ComInfo_Text[2]) { }
                column(ComInfo_Text_3; ComInfo_Text[3]) { }
                column(ComInfo_Text_4; ComInfo_Text[4]) { }
                column(ComInfo_Text_5; ComInfo_Text[5]) { }
                column(ComInfo_Text_6; ComInfo_Text[6]) { }
                column(ComInfo_Text_7; ComInfo_Text[7]) { }
                column(ComInfo_Text_8; ComInfo_Text[8]) { }
                column(DocInfo_1; DocInfo[1]) { }
                column(DocInfo_2; DocInfo[2]) { }
                column(DocInfo_3; DocInfo[3]) { }
                column(DocInfo_4; DocInfo[4]) { }
                column(DocInfo_5; DocInfo[5]) { }
                column(DocInfo_6; DocInfo[6]) { }
                column(DocInfo_9; DocInfo[9]) { }
                column(DocInfo_10; DocInfo[10]) { }
                column(ShipInfo_Text_1; ShipInfo_Text[1]) { }
                column(ShipInfo_Text_2; ShipInfo_Text[2]) { }
                column(ShipInfo_Text_3; ShipInfo_Text[3]) { }
                column(ShipInfo_Text_4; ShipInfo_Text[4]) { }
                column(ShipInfo_Text_5; ShipInfo_Text[5]) { }
                column(ShipInfo_Text_6; ShipInfo_Text[6]) { }
                column(ShipInfo_Text_9; ShipInfo_Text[9]) { }
                column(ShipInfo_Text_10; ShipInfo_Text[10]) { }
                column(IsoNo; IsoNo) { } //By MT iso
                //column(CaptionPaperTypeText; CaptionPaperTypeText) { } //### Customize insert 20230330 by NM for ASB2303-0299
                column(SelectedIndex; SelectedIndex) { }//Insert 20230927 by NM
                column(RowNo; RowNo) { }
                column(Amount; Amount) { }
                column(BWK_Description_EN; RecPaymentTerms."BWK Description EN") { }
                column(ShowDecription; ShowDecription) { }
                column(RecPaymentMethod_Description; RecPaymentMethod.Description) { }

                //Sales Line >>>>>>>>>>>>>>>>
                dataitem("Sales Invoice Line"; "Sales Invoice Line")
                {
                    DataItemTableView = sorting("Line No.") where("NXT Select to Report" = const(True));
                    DataItemLink = "Document No." = FIELD("No.");
                    column(SalesLine_No_; "No.") { }
                    column(SalesLine_Description; Description) { }
                    column(SalesLine_Description_2; "Description 2") { }
                    column(SalesLine_Unit_Price; "Unit Price") { }
                    column(SalesLine_Line_Discount_Amount; "Line Discount Amount") { }
                    column(SalesLine_Line_Amount; "Line Amount") { }
                    column(SalesLine_LineNo; LineNo) { }
                    column(SalesLine_Quantity; Quantity) { }
                    column(SalesLine_Unit_of_Measure_Code; "Unit of Measure Code") { }
                    column(SalesLine_DocumentNo; "Document No.") { } //Customize insert 20230228 by NM for ASB2302-0169
                    column(ItemNoAndUnitPrice; ItemNoAndUnitPrice) { }
                    trigger OnAfterGetRecord()
                    begin
                        //## Customize comment 20230228 by NM for ASB2302-0169 >>>
                        //if "No." <> '' then
                        //    LineNo += 1;
                        //## end comment 20230228 by NM for ASB2302-0169 <<<

                        //## Customize insert 20230228 by NM for ASB2302-0169 >>>
                        CurrDocNo := "Document No.";
                        if CurrDocNo <> OldDocNo then begin
                            Clear(LineNo);
                            Clear(RowNo);
                        end;

                        if (LoopNo > 1) and (CurrDocNo <> OldDocNo) then begin
                            Clear(LineNo);
                            Clear(RowNo);
                        end;

                        if ("No." <> '') and (OldDocNo = CurrDocNo) then begin
                            LineNo += 1;
                            RowNo += 1;
                        end else begin
                            if ("No." <> '') then begin
                                Clear(LineNo);
                                Clear(RowNo);
                                LineNo += 1;
                                RowNo += 1;
                            end;
                        end;

                        //CurrDocNo := "Document No.";
                        OldDocNo := "Document No.";
                        //## end insert 20230228 by NM for ASB2302-0169 <<<

                        Clear(ItemNoAndUnitPrice);
                        ItemNoAndUnitPrice := StrSubstNo('%1_%2', "No.", "Unit Price");
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    countComment: Integer;
                    lSalesInvHeader: Record "Sales Invoice Header";
                begin
                    //Init Value >>>>>>>
                    CUFunctionII."BWK SalesStatistic Posted"("No.", SalesStat, VatText);
                    CUFunction."BWK CompanyinformationByVat"(ComInfo_Text, "VAT Bus. Posting Group", false);
                    CUFunction."BWK SalesInformation Posted"("No.", DocInfo, 1);
                    CUFunction."BWK SalesInformation Posted"("No.", ShipInfo_Text, 2);
                    SalesHeader.CalcFields(Amount, "Amount Including VAT");
                    IF NOT RecCustomer.Get(SalesHeader."Sell-to Customer No.") then
                        RecCustomer.Init();
                    IF NOT RecPaymentTerms.GET(SalesHeader."Payment Terms Code") then
                        RecPaymentTerms.Init();
                    IF NOT RecCurrency.GET(SalesHeader."Currency Code") then
                        RecCurrency.Init();
                    IF NOT RecShipMethod.Get(SalesHeader."Shipment Method Code") then
                        RecShipMethod.Init();
                    IF NOT RecVatBus.Get("VAT Bus. Posting Group") then
                        RecVatBus.Init();
                    IF NOT RecSalesperson.GET("Salesperson Code") then
                        RecSalesperson.Init();
                    if Not RecPaymentMethod.GET("Payment Method Code") then
                        RecPaymentMethod.Init();

                    CurrencyCode := RecCurrency."ISO Code";
                    if "Currency Code" = '' then
                        CurrencyCode := 'THB';

                    if CurrencyCode = 'THB' then
                        // AmountText := CUFunction."BWK NumberThaiToText"(SalesStat[5])
                        AmountText := '( ' + DelStr(CUFunction."BWK NumberEngToText"(SalesStat[5], CurrencyCode), 1, 6) + ')'
                    else
                        AmountText := CUFunction."BWK NumberEngToText"(SalesStat[5], CurrencyCode);

                    //Init Value <<<<<<<<
                    //Get Comment Line >>>>>>
                    countComment := 0;
                    RecCommentLine.reset;
                    //RecCommentLine.SetRange("Document Type", RecCommentLine."Document Type"::Invoice);
                    RecCommentLine.SetRange("No.", "No.");
                    if RecCommentLine.findset then
                        repeat
                            countComment += 1;
                            if countComment <= 5 then
                                CommentText[countComment] := RecCommentLine.Comment;
                        until RecCommentLine.next = 0;
                    //Get Comment Line <<<<<<
                    //Set Branch Code >>>>>
                    if ((RecVatBus."BWK Head Office") OR (RecVatBus."BWK Branch Code" = '')) then
                        BranchName := '(สำนักงานใหญ่)'
                    else
                        BranchName := StrSubstNo('(สาขาที่ %1)', RecVatBus."BWK Branch Code");
                    //Set Branch Code <<<<<

                    //By Mt 14/10/22
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Sales Invoice ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Sales Invoice ISO";

                    //Customize insert 20230228 by NM for ASB2302-0169 >>>
                    // if CaptionPaperType = CaptionPaperType::" " then begin
                    //     CaptionPaperTypeText := '';
                    // end else
                    //     if CaptionPaperType = CaptionPaperType::"ต้นฉบับ" then begin
                    //         CaptionPaperTypeText := 'ต้นฉบับ/ORIGINAL';
                    //     end else
                    //         if CaptionPaperType = CaptionPaperType::"สำเนา" then begin
                    //             CaptionPaperTypeText := 'สำเนา/COPY';
                    //         end;
                    //Customize insert 20230228 by NM for ASB2302-0169 <<<

                    //Insert 20230927 by NM for ASB2309-0334 >>>
                    Clear(SelectedIndex);
                    if CaptionOptionThai = CaptionOptionThai::"ใบแจ้งหนี้" then begin
                        SelectedIndex := 1;
                    end;

                    if CaptionOptionThai = CaptionOptionThai::"ใบแจ้งหนี้/ใบกำกับภาษี" then begin
                        SelectedIndex := 2;
                    end;

                    //Edit BW.WW LEK Wannarat 19-04-2024 ASB2404-0275
                    if CaptionOptionThai = CaptionOptionThai::"ใบแจ้งหนี้/ใบส่งสินค้า" then begin
                        SelectedIndex := 3;
                    end;

                    if CaptionOptionThai = CaptionOptionThai::"ใบส่งสินค้า/ใบแจ้งหนี้/ใบกำกับภาษี" then begin
                        SelectedIndex := 4;
                    end;
                    //Edit BW.WW LEK Wannarat 19-04-2024 ASB2404-0275
                    //Insert 20230927 by NM for ASB2309-0334 <<<

                    lSalesInvHeader.GET("No.");
                    VatText := STRSUBSTNO('%1%', CUFunctionII."BWK GetVATPercent Posted"(lSalesInvHeader));
                    ShowDecription := RecVatBus."BWK Used Address (Eng)";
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
                Clear(RowNo);
                IF Number = 1 THEN BEGIN
                    CaptionPaperTypeText := 'ต้นฉบับ';
                    CaptionPaperTypeTextEng := '/ORIGINAL';
                    LoopNo := 1;
                END;

                IF Number = 2 THEN BEGIN
                    CaptionPaperTypeText := 'สำเนา';
                    CaptionPaperTypeTextEng := '/COPY';
                    LoopNo := 2;
                END;

            end;
        }
    }
    requestpage
    {
        layout
        {
            // area(content)
            // {
            //     group("BWK Options")
            //     {
            //         Caption = 'Options';
            //         field(CaptionOptionThai; CaptionOptionThai)
            //         {
            //             ApplicationArea = all;
            //             Caption = 'Caption';
            //             trigger OnValidate()
            //             begin
            //                 CaptionOptionEng := CaptionOptionThai;
            //             end;
            //         }
            //         field(PaperType; PaperType)
            //         {
            //             ApplicationArea = All;
            //             Caption = 'Paper Type';
            //         }
            //         //### Customize insert 20230330 by NM for ASB2303-0299 >>>
            //         // field(CaptionPaperType; CaptionPaperType)
            //         // {
            //         //     ApplicationArea = All;
            //         //     Caption = 'Payper Type';
            //         // }
            //         //### Customize insert 20230330 by NM for ASB2303-0299 <<<
            //     }
            // }
        }


    }


    trigger OnPreReport()
    begin
        ComInfo.Init();
        ComInfo.CalcFields(Picture)
    end;

    var
        RecSalesHeader: Record "Sales Header";
        RecSalesLine: Record "Sales Line";
        ComInfo: Record "Company Information";
        RecCustomer: Record Customer;
        RecPaymentTerms: Record "Payment Terms";
        RecCurrency: Record Currency;
        RecSalesperson: Record "Salesperson/Purchaser";
        RecShipMethod: Record "Shipment Method";
        LineNo: Integer;
        RecCommentLine: Record "Sales Comment Line";
        CommentText: Array[5] of Text[100];
        RecVatBus: Record "VAT Business Posting Group";
        BranchName: Text[100];
        CUFunction: Codeunit "BWK Function Center";
        CUFunctionII: Codeunit "BWK Function Center II";
        SalesStat: Array[100] of Decimal;
        VatText: Text[30];
        AmountText: Text[200];
        ComInfo_Text: Array[10] of Text[250];
        CustInfo_Text: Array[10] of Text[250];
        DocInfo: array[10] of Text[250];
        CurrencyCode: Code[20];
        CaptionOptionEng: Option INVOICE,"INVOICE/TAX INVOICE","INVOICE/DELIVERY ORDER","DELIVERY ORDER/INVOICE/TAX INVOICE";
        CaptionOptionThai: Option ใบแจ้งหนี้,"ใบแจ้งหนี้/ใบกำกับภาษี","ใบแจ้งหนี้/ใบส่งสินค้า","ใบส่งสินค้า/ใบแจ้งหนี้/ใบกำกับภาษี";
        ShipInfo_Text: array[10] of Text[250]; //BW.CT INSERT >> WC : ASB2102-0099 >> 17/02/2021
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        OldDocNo: Code[20];
        CurrDocNo: Code[20];
        CaptionPaperType: Option " ","ต้นฉบับ","สำเนา";//Customize insert 20230330 by NM for ASB2303-0299
        CaptionPaperTypeText: Text[30];
        SelectedIndex: Integer;
        PaperType: Option " ","ต้นฉบับและสำเนา";
        NoOfCopy: Integer;
        CaptionPaperTypeTextEng: Text[50];
        RowNo: Integer;
        LoopNo: Integer;
        ShowDecription: Boolean;
        RecPaymentMethod: record "Payment Method";
        ItemNoAndUnitPrice: Text;
}