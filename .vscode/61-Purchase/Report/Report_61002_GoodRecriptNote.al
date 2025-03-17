report 61002 "NXT Good Receipt Note"
{
    Caption = 'Good Receipt Note - NXT';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\61-Purchase\ReportDesigner\Report_61002_GoodRecriptNote.rdl';
    dataset
    {
        dataitem("Purch. Rcpt. Header"; "Purch. Rcpt. Header")
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.";
            column(Shortcut_Dimension_1_Code; "Shortcut Dimension 1 Code") { }
            column(companyInfor_Picture; companyInfor.Picture) { }
            column(PostingDate; format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            //column(DocumentDate; format("Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(DocumentNo; "No.") { }
            column(ExchangeRate; ExchangeRate) { }
            column(ComText_1; ComText[1]) { }
            column(ComText_2; ComText[2]) { }
            column(ComText_3; ComText[3]) { }
            column(ComText_4; ComText[4]) { }
            column(ComText_5; ComText[5]) { }
            column(ComText_6; ComText[6]) { }
            column(ComText_7; ComText[7]) { }
            column(ComText_8; ComText[8]) { }
            column(VendText_1; VendText[1]) { }
            column(VendText_2; VendText[2]) { }
            column(VendText_3; VendText[3]) { }
            column(VendText_4; VendText[4]) { }
            column(VendText_5; VendText[5]) { }
            column(VendText_6; VendText[6]) { }
            column(VendText_9; VendText[9]) { }
            column(VendText_10; VendText[10]) { }
            column(CreateDocBy; FunctionCenterII."BWK GetNameUSERID"("BWK Create By")) { }
            column(SplitDate_1; SplitDate[1]) { }
            column(SplitDate_2; SplitDate[2]) { }
            column(SplitDate_3; SplitDate[3]) { }
            column(Payment_Terms_Code; PaymentTerm.Description) { }
            column(Expected_Receipt_Date; format("Expected Receipt Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(CommentText_1; CommentText[1]) { }
            column(CommentText_2; CommentText[2]) { }
            column(CommentText_3; CommentText[3]) { }
            column(CommentText_4; CommentText[4]) { }
            column(TotalQuantity; TotalQuantity) { }
            column(Order_No_; "Order No.") { }
            column(ShowQR; ShowQR) { }//By Lek Add QR Code
            column(QRCode; QRCode) { }//By Lek Add QR Code
            column(IsoNo; IsoNo) { } //By MT iso	
            column(var_NotShowLotSerial; var_NotShowLotSerial) { }
            column(ShowUser; ShowUser) { }//Insert 20240124 by NM for ASB2401-0259
            column(DocumentDate; format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { } //Customize Insert BW MT for ASB2501-0266 30012025
            column(PODate; PoDate) { }//Customize Insert BW MT for ASB2501-0266 30012025
            column(PurchaseHeader_VendorInvNo; "Vendor Shipment No.") { }//Customize Insert BW MT for ASB2501-0541 11022025
            dataitem("Purch. Rcpt. Line"; "Purch. Rcpt. Line")
            {
                DataItemTableView = sorting("Document No.", "Line No.");
                DataItemLinkReference = "Purch. Rcpt. Header";
                DataItemLink = "Document No." = field("No.");
                column(LineNo; LineNo) { }
                column(Line_No_; "Line No.") { }
                column(No_; "No.") { }
                column(Description; Description + ' ' + "Description 2") { }
                column(Quantity; Quantity) { }
                column(Unit_of_Measure_Code; "Unit of Measure Code") { }
                column(Location_Code; "Location Code") { }
                column(Direct_Unit_Cost; "Direct Unit Cost") { }
                column(Line_Discount__; "Line Discount %") { }
                dataitem("Item Ledger Entry"; "Item Ledger Entry")
                {
                    DataItemTableView = sorting("Entry No.");
                    DataItemLinkReference = "Purch. Rcpt. Line";
                    DataItemLink = "Document No." = field("Document No."), "Document Line No." = field("Line No.");
                    column(LotSeriesNo; LotSeriesNo) { }
                    column(Tracking_Lot_No_; "Lot No.") { }
                    column(Tracking_Serial_No_; "Serial No.") { }
                    column(ver_SerialNo; ver_SerialNo) { }
                    column(ver_LotNo; ver_LotNo) { }
                    column(ver_ExpireDate; ver_ExpireDate) { }
                    column(Ledger_Entry_Quantity; Quantity) { }
                    column(Ledger_Entry_Location; "Location Code") { }
                    column(Ledger_Entry_Expiration_Date; format("Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }

                    trigger OnAfterGetRecord()
                    begin
                        LotSeriesNo := '';
                        if "Lot No." <> '' then
                            LotSeriesNo := "Lot No."
                        else
                            LotSeriesNo := "Serial No.";

                        if LotSeriesNo = '' then
                            CurrReport.Skip();

                        if "Expiration Date" = 0D then
                            ver_ExpireDate := '' else
                            ver_ExpireDate := 'Expire Date : ';

                        if "Lot No." = '' then
                            ver_LotNo := '' else
                            ver_LotNo := 'Lot No. : ';

                        if "Serial No." = '' then
                            ver_SerialNo := '' else
                            ver_SerialNo := 'Serial No. : ';

                    end;

                }
                trigger OnAfterGetRecord()
                begin
                    if "No." <> '' then
                        LineNo += 1;
                end;

            }

            trigger OnPreDataItem()
            begin
                companyInfor.get;
                companyInfor.CalcFields(Picture);

                //Insert 20240124 by NM for ASB2401-0259 >>>
                PurchPayableSetup.Get();
                if PurchPayableSetup."BWK Show User On Pur Rec Doc" then begin
                    ShowUser := true;
                end else begin
                    ShowUser := false;
                end;
                //End Insert 20240124 by NM for ASB2401-0259 <<<

                //By Mt 14/10/22					
                Clear(IsoNo);
                GeneledgerSetup.Get();
                if GeneledgerSetup."Posted purchase Receipt ISO" <> '' then
                    IsoNo := GeneledgerSetup."Posted purchase Receipt ISO";

            end;

            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                NewDate: Date;
                PurchaserecriptLine: Record "Purch. Rcpt. Line";
            begin

                FunctionCenter."BWK CompanyinformationByVat"(ComText, "VAT Bus. Posting Group", false);
                FunctionCenterII."BWK PurchasePostedVendorInformation"(0, "No.", VendText, 0);
                FunctionCenter."BWK ConvExchRate"("Currency Code", "Currency Factor", ExchangeRate);
                FunctionCenterII."BWK GetPurchaseComment"(PurchaseType::Receipt, "No.", 0, CommentText);
                NewDate := "Purch. Rcpt. Header"."Posting Date";
                SplitDate[1] := Format(NewDate, 0, '<Day,2>');
                SplitDate[2] := Format(NewDate, 0, '<Month,2>');
                SplitDate[3] := Format(NewDate, 0, '<Year4>');
                PurchaserecriptLine.reset;
                PurchaserecriptLine.SetRange("Document No.", "No.");
                PurchaserecriptLine.CalcSums(Quantity);
                TotalQuantity := PurchaserecriptLine.Quantity;
                if not PaymentTerm.GET("Payment Terms Code") then
                    PaymentTerm.init;

                LDocNo := Format("No.");
                //QRCode := FunctionCenter.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20
                // GenQRInReport.DoGenerateBarcode(LDocNo, 5, TempB);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                if ShowQR then//Insert 20240518 by NM for control show qr
                    QRCode := FunctionCenter.CreateBarcodeNew(LDocNo);//Insert 20240507 by NM for new url QR Code

                clear(PoDate);
                PurchaseHeader.reset;
                PurchaseHeader.SetFilter("No.", '%1', "Purch. Rcpt. Header"."Order No.");
                PurchaseHeader.setfilter("Document Type", '%1', PurchaseHeader."Document Type"::Order);
                if PurchaseHeader.FindFirst() then
                    PoDate := PurchaseHeader."Order Date";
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

                field(var_NotShowLotSerial; var_NotShowLotSerial)
                {
                    ApplicationArea = All;
                    Caption = 'Not Show Lot & Serial';
                }
            }

        }
    }
    //End By Lek Add QR Code
    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        companyInfor: Record "Company Information";
        ExchangeRate: Text[20];
        ComText: array[10] Of Text[250];
        VendText: array[10] Of Text[250];
        BranchCode: Text[50];
        SplitDate: Array[3] of Text[20];
        AmtText: Text[1024];
        TotalAmt: array[100] of Decimal;
        CommentText: Array[100] of Text[250];
        VatText: Text[50];
        LineNo: Integer;
        LotSeriesNo: Code[30];
        TotalQuantity: Decimal;
        PaymentTerm: Record "Payment Terms";
        PurchaseType: Enum "Purchase Comment Document Type";
        ver_ExpireDate: Text;
        ver_SerialNo: Text;
        ver_LotNo: Text;
        QRCode: Text;//By Lek Add QR Code
        ShowQR: Boolean;//By Lek Add QR Code
        GenQRInReport: Codeunit "BWK Gen. QR Code Report";//By Lek Add QR Code
        // TempB: Record TempBlob;//By Lek Add QR Code
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        var_NotShowLotSerial: Boolean;
        PurchPayableSetup: Record "Purchases & Payables Setup";//Insert 20240124 by NM
        ShowUser: Boolean;//Insert 20240124 by NM
        PoDate: Date;
        PurchaseHeader: record "Purchase Header";
}