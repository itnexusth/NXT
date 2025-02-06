report 62012 "NXT - Report Sales Order ENG"
{
    Caption = 'NXT - Sales Order (ENG)';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62012_SalesOrderENG.rdl';
    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            //Compay Information >>>>>>>>>>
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
            column(SalesHeader_Customer_Name; "Sell-to Customer Name" + "Sell-to Customer Name 2") { }
            column(SalesHeader_Sell_to_Address; "Sell-to Address" + "Sell-to Address 2" + ' ' + "Sell-to City" + ' ' + "Sell-to Post Code") { }
            column(SalesHeader_Sell_to_Fax_Phone; RecCustomer."Phone No.") { }
            column(SalesHeader_Amount; Amount) { }
            column(SalesHeader_Amount_Including_VAT; "Amount Including VAT") { }
            column(SalesHeader_PaymentTermsCode; "Payment Terms Code") { }
            column(SalesHeader_PaymentMethodCode; "Payment Method Code") { }
            column(SalesHeader_ExternalDocumentNo; "External Document No.") { }
            column(SalesHeader_OrderDate; Format("Order Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(SalesHeader_PostingDate; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(SalesHeader_Shipment_Date; Format("Shipment Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(SalesHeader_Requested_Delivery_Date; Format("Requested Delivery Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(SalesHeader_Currency_Code; CurrencyCode) { }
            column(SalesHeader_PaymentTerms; RecPaymentTerms.Description) { }
            column(SalesHeader_ShipmentMethod; RecShipMethod.Description) { }
            column(SalesHeader_Sell_to_Contact; "Sell-to Contact") { }
            column(SalesHeader_CommentText_1; CommentText[1]) { }
            column(SalesHeader_CommentText_2; CommentText[2]) { }
            column(SalesHeader_CommentText_3; CommentText[3]) { }
            column(SalesHeader_CommentText_4; CommentText[4]) { }
            column(SalesHeader_CommentText_5; CommentText[5]) { }
            //column(SalesHeader_BranchName; BranchName) { }//Comment By BW MT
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
            column(ComInfo_Text_5; ' ' + ComInfo_Text[5]) { }
            column(ComInfo_Text_6; ComInfo_Text[6]) { }
            column(ComInfo_Text_7; ComInfo_Text[7]) { }
            column(ComInfo_Text_8; ComInfo_Text[8]) { }
            column(SalesHeader_Sell_to_Phone_No; "Sell-to Phone No.") { }
            column(SalesHeader_VAT_Registration; "VAT Registration No.") { }
            column(Getuser; userfullname) { }
            column(ShowQR; ShowQR) { }//By Lek Add QR Code
            column(QRCode; QRCode) { }//By Lek Add QR Code
            column(Namperson; Namperson) { }
            column(Phoneperson; Phoneperson) { }
            column(Emailperson; Emailperson) { }
            column(IsoNo; IsoNo) { } //By MT iso
            column(ShowExternal; ShowExternal) { }//Customize Insert BW MT for ASB2501-0260 30012025
            column(Ship_to_Name; "Ship-to Name") { }

            //Sales Line >>>>>>>>>>>>>>>>
            dataitem(SalesLine; "Sales Line")
            {
                DataItemTableView = sorting("Line No.");
                DataItemLink = "Document Type" = FIELD("Document Type"), "Document No." = FIELD("No.");
                column(SalesLine_No_; "No.") { }
                column(SalesLine_Description; Description) { }
                column(SalesLine_Description_2; "Description 2") { }
                column(SalesLine_Unit_Price; "Unit Price") { }
                column(SalesLine_Line_Discount_Amount; "Line Discount Amount") { }
                column(SalesLine_Line_Amount; "Line Amount") { }
                column(SalesLine_LineNo; LineNo) { }
                column(SalesLine_Quantity; Quantity) { }
                column(SalesLine_Unit_of_Measure_Code; "Unit of Measure Code") { }
                column(SalesInfo_Text_1; SalesInfo_Text[1]) { }
                column(SalesInfo_Text_2; SalesInfo_Text[2]) { }
                column(SalesInfo_Text_3; SalesInfo_Text[3]) { }
                column(SalesInfo_Text_4; SalesInfo_Text[4]) { }
                column(SalesInfo_Text_5; SalesInfo_Text[5]) { }
                column(SalesInfo_Text_6; SalesInfo_Text[6]) { }
                column(SalesInfo_Text_9; SalesInfo_Text[9]) { }
                column(SalesInfo_Text_10; SalesInfo_Text[10]) { }
                column(GExchangeRate; GExchangeRate) { }
                column(Price_description; "Price description") { }
                trigger OnAfterGetRecord()
                begin
                    If "No." <> '' then
                        LineNo += 1;
                end;
            }

            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
            begin

                //Init Value >>>>>>>
                CUFunctionII."BWK SalesStatistic"("Document Type", "No.", SalesStat, VatText);
                CUFunction."BWK CompanyinformationByVat"(ComInfo_Text, "VAT Bus. Posting Group", true);
                CUFunction."BWK SalesInformation2Eng"("Document Type", "No.", SalesInfo_Text, 0);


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
                    RecVatBus.Init;

                CurrencyCode := RecCurrency."ISO Code";
                if CurrencyCode = '' then begin
                    CurrencyCode := 'THB';
                    GExchangeRate := 1;
                end else begin
                    GExchangeRate := 1 / "Currency Factor";
                end;

                // if CurrencyCode = 'THB' then
                //     AmountText := CUFunction."BWK NumberEngToText"(SalesStat[5], CurrencyCode)
                // else
                AmountText := CUFunction."BWK NumberEngToText"(SalesStat[5], CurrencyCode);



                //Init Value <<<<<<<<
                //Get Comment Line >>>>>>
                countComment := 0;
                RecCommentLine.reset;
                RecCommentLine.SetRange("Document Type", "Document Type");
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
                    BranchName := '(สำนักงานใหญ่/Head Office)'
                else
                    BranchName := StrSubstNo('(สาขาที่ %1)', RecVatBus."BWK Branch Code");
                //Set Branch Code <<<<<

                //Set user login >>>>>
                //vgUserIDText := USERID;//Comment 20240327 by NM for ASB2403-0378
                vgUserIDText := "BWK Create By";//Insert 20240327 by NM for ASB2403-0378
                Getuser.Reset();
                Getuser.SetFilter("User Name", '%1', vgUserIDText);
                if Getuser.FindFirst() then
                    userfullname := Getuser."Full Name";
                //Set user login <<<<<

                LDocNo := Format("No.");
                //QRCode := CUFunction.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20
                // GenQRInReport.DoGenerateBarcode(LDocNo, 5, TempB);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                if ShowQR then//Insert 20240518 by NM for control show qr
                    QRCode := CUFunction.CreateBarcodeNew(LDocNo);//Insert 20240507 by NM for new url QR Code
                //29/7/22 By ying ASB2209-0097
                if SalesperPurchas.Get(SalesHeader."Salesperson Code") then begin
                    Namperson := SalesperPurchas.Name;
                    Phoneperson := SalesperPurchas."Phone No.";
                    Emailperson := SalesperPurchas."E-Mail";
                end;
                //--------------------------

                //By Mt 14/10/22
                Clear(IsoNo);
                GeneledgerSetup.Get();
                if GeneledgerSetup."BWK Sales Order (TH) ISO" <> '' then
                    IsoNo := GeneledgerSetup."BWK Sales Order (TH) ISO";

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
                field(ShowExternal; ShowExternal)//Customize Insert BW MT for ASB2501-0260 30012025
                {
                    ApplicationArea = All;
                    Caption = 'Show External Document No.';
                }

            }

        }
    }
    //End By Lek Add QR Code

    trigger OnPreReport()
    begin
        ComInfo.Init();
        ComInfo.CalcFields(Picture)
    end;

    trigger OnInitReport()
    begin
        ShowQR := true;
    end;

    var
        VatBusiness: Record "VAT Business Posting Group";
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
        CurrencyCode: Code[20];
        //BW.CT Insert >> WC : ASB2102-0080 >> 16/02/2021 >>
        SalesInfo_Text: array[10] of Text[250];
        GExchangeRate: Decimal;
        GRecGLSetup: Record "General Ledger Setup";

        Getuser: Record User;
        vgUserIDText: Text[50];

        userfullname: Text;
        QRCode: Text;//By Lek Add QR Code
        ShowQR: Boolean;//By Lek Add QR Code
        GenQRInReport: Codeunit "BWK Gen. QR Code Report";//By Lek Add QR Code
                                                          // TempB: Record TempBlob;//By Lek Add QR Code
                                                          //BW.CT Insert << WC : ASB2102-0080 << 16/02/2021 <<
        Namperson, Phoneperson, Emailperson : Text;
        SalesperPurchas: Record "Salesperson/Purchaser";
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        ShowExternal: Boolean;//Customize Insert BW MT for ASB2501-0260 30012025

}
