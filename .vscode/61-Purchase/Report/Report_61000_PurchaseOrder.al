report 61000 "NXT PurchaseOrder"
{
    Caption = 'Purchase Order';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\61-Purchase\ReportDesigner\Report_61000_PurchaseOrder.rdl';
    dataset
    {
        dataitem(Integer; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem(PurchaseHeader; "Purchase Header")
            {
                DataItemTableView = sorting("Document Type", "No.");
                RequestFilterFields = "Document Type", "No.";
                column(Shortcut_Dimension_1_Code; "Shortcut Dimension 1 Code") { }
                column(companyInfor_Picture; companyInfor.Picture) { }
                column(PostingDate; format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(OrderDate; format("Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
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
                //column(CreateDocBy; FunctionCenterII."BWK GetNameUSERID"("BWK Create By")) { }//Comment 20240322 by NM for ASB2403-0336
                // column(CreateDocBy; FunctionCenterII."BWK GetFullNameUSERID"("BWK Create By")) { }//Insert 20240322 by NM for ASB2403-0336
                column(CreateDocBy; PurchaserName) { }//Insert 20240322 by NM for ASB2403-0336
                column(SplitDate_1; SplitDate[1]) { }
                column(SplitDate_2; SplitDate[2]) { }
                column(SplitDate_3; SplitDate[3]) { }
                column(AmtText; AmtText) { }
                column(TotalAmt_1; TotalAmt[1]) { }
                column(TotalAmt_2; TotalAmt[2]) { }
                column(TotalAmt_3; TotalAmt[3]) { }
                column(TotalAmt_4; TotalAmt[4]) { }
                column(TotalAmt_5; TotalAmt[5]) { }
                column(VatText; VatText) { }
                column(Payment_Terms_Code; PaymentTerm.Description) { }
                column(Expected_Receipt_Date; format("Expected Receipt Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(CommentText_1; CommentText[1]) { }
                column(CommentText_2; CommentText[2]) { }
                column(CommentText_3; CommentText[3]) { }
                column(CommentText_4; CommentText[4]) { }
                column(CommentText_5; CommentText[5]) { }
                //column(Comment; GComment) { }
                column(ShowQR; ShowQR) { }//By Lek Add QR Code
                column(QRCode; QRCode) { }//By Lek Add QR Code
                column(IsoNo; IsoNo) { } //By MT iso	
                column(Signature; UserSetup."BWK Signature") { }
                column(PageType; PageType) { } //Customize insert 20230331 ASB2303-0420 by MT
                column(UserApprove; UserApprove) { }
                column(ShowUser; ShowUser) { }//Insert 20240124 by NM for ASB2401-0259
                column(ApproveSplitDate_1; ApproveSplitDate[1]) { }
                column(ApproveSplitDate_2; ApproveSplitDate[2]) { }
                column(ApproveSplitDate_3; ApproveSplitDate[3]) { }
                column(UserSetupSender_Signature; UserSetupSender."BWK Signature") { }//Insert 20241015 by NM for ASB2410-0300 >>>
                column(NXT_Shipping_to_Address1; shiptextaddress) { }//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
                column(NXT_Shipping_to_Address2; shiptextaddress2) { }//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
                column(NXT_Shipping_to_Address; shiptextname) { }//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021

                dataitem("Purchase Line"; "Purchase Line")
                {
                    DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
                    DataItemLinkReference = PurchaseHeader;
                    DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                    column(LineNo; LineNo) { }
                    column(Line_No_; "Line No.") { }
                    column(No_; "No.") { }
                    column(Description; Description + ' ' + "Description 2") { }
                    column(Quantity; Quantity) { }
                    column(Unit_of_Measure_Code; "Unit of Measure Code") { }
                    column(Location_Code; "Location Code") { }
                    column(Direct_Unit_Cost; "Direct Unit Cost") { }
                    column(Line_Discount__; "Line Discount %") { }
                    column(Line_Amount; "Line Amount") { }
                    column(RowNo; RowNo) { }

                    dataitem("Reservation Entry"; "Reservation Entry")
                    {
                        DataItemTableView = sorting("Entry No.");
                        DataItemLinkReference = "Purchase Line";
                        DataItemLink = "Source ID" = field("Document No."), "Source Ref. No." = field("Line No.");
                        column(LotSeriesNo; LotSeriesNo) { }
                        column(Reservation_Quantity; Quantity) { }
                        column(Reservation_Location_Code; "Location Code") { }
                        column(Expiration_Date; format("Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                        trigger OnAfterGetRecord()
                        begin
                            LotSeriesNo := '';
                            if "Lot No." <> '' then
                                LotSeriesNo := "Lot No."
                            else
                                LotSeriesNo := "Serial No.";
                        end;
                    }
                    dataitem("Purch. Comment Line"; "Purch. Comment Line")// add comment sheet by ying 28/12/21
                    {
                        DataItemTableView = sorting("Document Type", "No.", "Line No.");
                        DataItemLinkReference = "Purchase Line";
                        DataItemLink = "No." = field("Document No."), "Document Line No." = field("Line No.");

                        column(GComment; Comment) { }
                        column(No; "No.") { }
                        column(LineNoComment; "Line No.") { }

                        trigger OnAfterGetRecord()
                        var
                            myInt: Integer;
                        begin

                        end;
                    }
                    trigger OnAfterGetRecord()
                    var
                        Pu: Record "Purch. Comment Line";
                    begin
                        if "No." <> '' then
                            LineNo += 1;

                        if "No." <> '' then
                            RowNo += 1;

                    end;
                }
                trigger OnPreDataItem()
                begin
                    companyInfor.get;
                    companyInfor.CalcFields(Picture);
                    //Insert 20240124 by NM for ASB2401-0259 >>>
                    PurchPayableSetup.Get();
                    if PurchPayableSetup."BWK Show User On PO DocTH" then begin
                        ShowUser := true;
                    end else begin
                        ShowUser := false;
                    end;
                    //End Insert 20240124 by NM for ASB2401-0259 <<<


                    //By Mt 14/10/22					
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Purchase Order(TH) ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Purchase Order(TH) ISO";

                end;

                trigger OnAfterGetRecord()
                var
                    NewDate: Date;
                    countComment: Integer;
                    LDocNo: Text;
                begin
                    FunctionCenter."BWK CompanyinformationByVat"(ComText, "VAT Bus. Posting Group", false);
                    FunctionCenter."BWK PurchaseInformation3"("Document Type", "No.", VendText, 0);
                    FunctionCenter."BWK ConvExchRate"("Currency Code", "Currency Factor", ExchangeRate);
                    FunctionCenterII."BWK PurchStatistic"("Document Type", "No.", TotalAmt, VatText);
                    FunctionCenterII."BWK GetPurchaseComment"("Document Type", "No.", 0, CommentText);

                    if "Currency Code" = '' then
                        AmtText := FunctionCenter."BWK NumberThaiToTextCutBathWhenZero"(TotalAmt[5])
                    else
                        AmtText := FunctionCenter."BWK NumberEngToText"(TotalAmt[5], "Currency Code");

                    // NewDate := DT2Date("BWK Create DateTime");
                    NewDate := PurchaseHeader."Document Date";
                    SplitDate[1] := Format(NewDate, 0, '<Day,2>');
                    SplitDate[2] := Format(NewDate, 0, '<Month,2>');
                    SplitDate[3] := Format(NewDate, 0, '<Year4>');
                    if not PaymentTerm.GET("Payment Terms Code") then
                        PaymentTerm.init;


                    LDocNo := Format("No.");
                    //QRCode := FunctionCenter.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                    if ShowQR then//Insert 20240518 by NM for control show qr
                        QRCode := FunctionCenter.CreateBarcodeNew(LDocNo);//Insert 20240507 by NM for new url QR Code

                    //BW MT ASB2211-0528---30/11/22
                    if PurchaseHeader.Status = PurchaseHeader.Status::Released then begin
                        ApprovalEntry.Reset();
                        ApprovalEntry.SetFilter("Document No.", '%1', PurchaseHeader."No.");
                        ApprovalEntry.SetFilter(Status, '%1', ApprovalEntry.Status::Approved);
                        if ApprovalEntry.FindLast() then begin
                            //UserApprove := ApprovalEntry."Approver ID";//Customize Insert For ASB2307-0026 20072023
                            //Insert 20240322 by NM for ASB2403-0336 >>>
                            // UserApprove := FunctionCenterII."BWK GetFullNameUSERID"(ApprovalEntry."Approver ID");
                            // ApproveDate := DT2Date(ApprovalEntry."Last Date-Time Modified");
                            // ApproveSplitDate[1] := Format(ApproveDate, 0, '<Day,2>');
                            // ApproveSplitDate[2] := Format(ApproveDate, 0, '<Month,2>');
                            // ApproveSplitDate[3] := Format(ApproveDate, 0, '<Year4>');

                            //End insert 20240322 by NM for ASB2403-0336 <<<
                            UserSetup.Reset();
                            UserSetup.SetFilter("User ID", '%1', ApprovalEntry."Approver ID");
                            if UserSetup.FindFirst() then begin
                                UserSetup.CalcFields("BWK Signature");
                            end;
                        end;

                        //Insert 20241015 by NM for ASB2410-0300 >>>
                        UserSetupSender.Reset();
                        UserSetupSender.SetFilter("User ID", '%1', PurchaseHeader."BWK Create By");
                        if UserSetupSender.FindFirst() then begin
                            UserSetupSender.CalcFields("BWK Signature");
                        end;
                        //Insert 20241015 by NM for ASB2410-0300 <<<


                    end;
                    //--END--------------------
                    //Customize BW.WW LEK Wannarat ASB2412-0022 02-12-2024
                    ApproveDate := PurchaseHeader."Document Date";
                    ApproveSplitDate[1] := Format(ApproveDate, 0, '<Day,2>');
                    ApproveSplitDate[2] := Format(ApproveDate, 0, '<Month,2>');
                    ApproveSplitDate[3] := Format(ApproveDate, 0, '<Year4>');

                    PurchaserCode.Reset();
                    PurchaserCode.SetFilter(Code, '%1', PurchaseHeader."Purchaser Code");
                    if PurchaserCode.FindFirst() then
                        PurchaserName := PurchaserCode.Name;
                    //Customize BW.WW LEK Wannarat ASB2412-0022 02-12-2024

                    //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
                    shippingAddress.Reset();
                    shippingAddress.SetFilter("NXT Code", '%1', PurchaseHeader."NXT Shipping to Address");
                    if shippingAddress.FindFirst() then begin
                        shiptextAddress := shippingAddress."NXT Address";
                        shiptextAddress2 := shippingAddress."NXT Address 2";
                        shiptextname := shippingAddress."NXT Name";
                    end;
                    //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021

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
                // field(PageType; PageType) //Customize insert 20230331 by MT for ASB2303-0420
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
    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        companyInfor: Record "Company Information";
        ExchangeRate: Text[20];
        ComText: array[10] Of Text[250];
        VendText: array[10] Of Text[250];
        BranchCode: Text[50];
        SplitDate: Array[3] of Text[20];
        ApproveSplitDate: Array[3] of Text[20];//Insert 20240322 by NM for ASB2403-0336
        ApproveDate: date;//Insert 20240322 by NM for ASB2403-0336
        AmtText: Text[1024];
        TotalAmt: array[100] of Decimal;
        CommentText: Array[100] of Text[250];
        VatText: Text[50];
        LineNo: Integer;
        LotSeriesNo: Code[30];
        PaymentTerm: Record "Payment Terms";
        PurchaseLine: Record "Purchase Line";
        LpurCommemtline: Record "Purch. Comment Line";
        GComment: Text;
        QRCode: Text;//By Lek Add QR Code
        ShowQR: Boolean;//By Lek Add QR Code
        GenQRInReport: Codeunit "BWK Gen. QR Code Report";//By Lek Add QR Code
        // TempB: Record TempBlob;//By Lek Add QR Code
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        UserSetup: Record "User Setup";
        ApprovalEntry: Record "Approval Entry";
        PageType: Option " ","ต้นฉบับ/Original","สำเนา/Copy";
        PaperType: Option " ","ต้นฉบับและสำเนา";
        NoOfCopy: Integer;
        RowNo: Integer;
        CaptionPaperTypeText: Text[50];
        CaptionPaperTypeTextEng: Text[50];
        UserApprove: Text[50];
        PurchPayableSetup: Record "Purchases & Payables Setup";//Insert 20240124 by NM
        ShowUser: Boolean;//Insert 20240124 by NM
        UserSetupSender: Record "User Setup";//Insert 20241015 by NM for ASB2410-0300
        PurchaserName: Text[250];
        PurchaserCode: Record "Salesperson/Purchaser";
        shiptextAddress: Text[100];
        shiptextAddress2: Text[50];
        shiptextname: Text[50];
        shippingAddress: Record "NXT Shipping to Address";
}