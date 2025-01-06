//Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
report 62005 "NXT - Sales Shipment"
{
    Caption = 'NXT - Sales Shipment';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62005_SalesShipment.rdl';
    dataset
    {
        dataitem(CopyLoop; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem(SalesShipmentHeader; "Sales Shipment Header")
            {
                column(ComInfo_Text_1; ComInfo_Text[1]) { }
                column(ComInfo_Text_2; ComInfo_Text[2]) { }
                column(ComInfo_Text_3; ComInfo_Text[3]) { }
                column(ComInfo_Text_4; ComInfo_Text[4]) { }
                column(ComInfo_Text_5; ComInfo_Text[5]) { }
                column(ComInfo_Text_6; ComInfo_Text[6]) { }
                column(ComInfo_Text_7; ComInfo_Text[7]) { }
                column(ComInfo_Text_8; ComInfo_Text[8]) { }
                column(ComInfo_Picture; RecComInfo.Picture) { }
                column(CustInfo_Text_1; CustInfo_Text[1]) { }
                column(CustInfo_Text_2; CustInfo_Text[2]) { }
                column(CustInfo_Text_3; CustInfo_Text[3]) { }
                column(CustInfo_Text_4; CustInfo_Text[4]) { }
                column(CustInfo_Text_5; CustInfo_Text[5]) { }
                column(CustInfo_Text_6; CustInfo_Text[6]) { }
                column(CustInfo_Text_9; CustInfo_Text[9]) { }
                column(CustInfo_Text_10; CustInfo_Text[10]) { }
                column(ShipInfo_Text_1; ShipInfo_Text[1]) { }
                column(ShipInfo_Text_2; ShipInfo_Text[2]) { }
                column(ShipInfo_Text_3; ShipInfo_Text[3]) { }
                column(ShipInfo_Text_4; ShipInfo_Text[4]) { }
                column(ShipInfo_Text_5; ShipInfo_Text[5]) { }
                column(ShipInfo_Text_6; ShipInfo_Text[6]) { }
                column(ShipInfo_Text_9; ShipInfo_Text[9]) { }
                column(ShipInfo_Text_10; ShipInfo_Text[10]) { }
                column(PaymentTerms; RecPaymentTerms.Description) { }
                column(Header_No_; "No.") { }
                column(Header_Document_Date; Format("Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(Header_Due_Date; Format("Due Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(External_Document_No_; "External Document No.") { }
                column(SalesHeader_Sell_to_Phone_No; 'เบอร์โทร: ' + "Sell-to Phone No.") { }
                column(SalesHeader_VAT_Registration; 'เลขประจำตัวผู้เสียภาษี: ' + "VAT Registration No.") { }
                column(CreateDocBy; vgUserIDText) { }
                column(SplitDate_1; SplitDate[1]) { }
                column(SplitDate_2; SplitDate[2]) { }
                column(SplitDate_3; SplitDate[3]) { }
                column(ShowQR; ShowQR) { }//By Lek Add QR Code
                column(QRCode; QRCode) { }//By Lek Add QR Code
                column(IsoNo; IsoNo) { } //By MT iso
                column(var_NotShowLotSerial; var_NotShowLotSerial) { }
                column(PageType; PageType) { } //Customize insert 20230331 ASB2303-0416 by MT
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
                column(SalesHeader_CommentText_1; CommentText[1]) { }
                column(SalesHeader_CommentText_2; CommentText[2]) { }
                column(SalesHeader_CommentText_3; CommentText[3]) { }
                column(SalesHeader_CommentText_4; CommentText[4]) { }
                column(SalesHeader_CommentText_5; CommentText[5]) { }
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016

                dataitem(SalesShipmentLine; "Sales Shipment Line")
                {
                    DataItemTableView = sorting("Line No.");
                    DataItemLink = "Document No." = field("No.");
                    column(Line_LineNo; LineNo) { }
                    column(Line_No_; "No.") { }
                    column(Line_Line_No_; "Line No.") { }
                    column(Line_Description; Description) { }
                    column(Line_Description_2; "Description 2") { }
                    column(Line_Quantity; Quantity) { }
                    column(Line_Unit_of_Measure_Code; "Unit of Measure Code") { }
                    column(RowNo; RowNo) { }

                    dataitem(ItemLedgerEntry; "Item Ledger Entry")
                    {
                        DataItemTableView = sorting("Entry No.");
                        DataItemLink = "Document No." = field("Document No."), "Document Line No." = field("Line No."), "Item No." = FIELD("No.");
                        column(Tracking_Lot_No_; "Lot No.") { }
                        column(Tracking_Serial_No_; "Serial No.") { }
                        column(Tracking_Quantity__Base_; -Quantity) { }
                        column(Tracking_Expiration_Date; Format("Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                        column(ver_ExpireDate; ver_ExpireDate) { }
                        column(ver_SerialNo; ver_SerialNo) { }
                        column(ver_LotNo; ver_LotNo) { }

                        trigger OnAfterGetRecord()
                        begin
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
                        if SalesShipmentLine.Quantity <> 0 then
                            LineNo += 1;

                        if SalesShipmentLine.Quantity <> 0 then
                            RowNo += 1;
                    end;
                }
                trigger OnPreDataItem()
                begin
                    RecComInfo.get();
                    RecComInfo.CalcFields(Picture);

                    //By Mt 14/10/22
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Posted Sales Shipment ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Posted Sales Shipment ISO";

                end;

                trigger OnAfterGetRecord()
                var
                    LDocNo: Text;
                    countComment: Integer;
                begin
                    CUFunction."BWK CompanyinformationByVat"(ComInfo_Text, "VAT Bus. Posting Group", false);
                    CUFunctionII."BWK SalesPostedCustomerInformation"(0, "No.", CustInfo_Text, 0);
                    CUFunctionII."BWK SalesPostedCustomerInformation"(0, "No.", ShipInfo_Text, 2);
                    if not VatBusiness.get("VAT Bus. Posting Group") then
                        VatBusiness.Init();

                    if not RecPaymentTerms.Get("Payment Terms Code") then
                        RecPaymentTerms.Init();

                    if SplitDate[1] = '' then begin
                        SplitDate[1] := Format("Posting Date", 0, '<Day,2>');
                        SplitDate[2] := Format("Posting Date", 0, '<Month,2>');
                        SplitDate[3] := Format("Posting Date", 0, '<Year4>');
                    end;

                    vgUserIDText := USERID;
                    vgUserIDText := CUFunctionII."BWK GetName"(vgUserIDText);

                    LDocNo := Format("No.");
                    //QRCode := CUFunction.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20
                    // GenQRInReport.DoGenerateBarcode(LDocNo, 5, TempB);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                    if ShowQR then//Insert 20240518 by NM for control show qr
                        QRCode := CUFunction.CreateBarcodeNew(LDocNo);//Insert 20240507 by NM for new url QR Code

                    //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
                    //Get Comment Line >>>>>>
                    countComment := 0;
                    RecCommentLine.reset;
                    RecCommentLine.SetRange("Document Type", RecCommentLine."Document Type"::Shipment);
                    RecCommentLine.SetRange("No.", SalesShipmentHeader."No.");
                    if RecCommentLine.findset then
                        repeat
                            countComment += 1;
                            if countComment <= 5 then
                                CommentText[countComment] := RecCommentLine.Comment;
                        until RecCommentLine.next = 0;
                    //Get Comment Line <<<<<<
                    //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016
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

                field(var_NotShowLotSerial; var_NotShowLotSerial)
                {
                    ApplicationArea = All;
                    Caption = 'Not Show Lot & Serial';
                }

                field(PaperType; PaperType)
                {
                    ApplicationArea = All;
                    Caption = 'Paper Type';
                }
                // field(PageType; PageType) //Customize insert 20230331 by MT for ASB2303-0416
                // {
                //     ApplicationArea = All;
                //     OptionCaption = ' , ต้นฉบับ, สำเนา';
                // }
            }

        }
    }
    //End By Lek Add QR Code
    var
        VatBusiness: Record "VAT Business Posting Group";
        ver_ExpireDate: Text;
        ver_SerialNo: Text;
        ver_LotNo: Text;
        CUFunction: Codeunit "BWK Function Center";
        CUFunctionII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[100] of Text[250];
        CustInfo_Text: Array[10] of Text[100];
        ShipInfo_Text: Array[10] of Text[100];
        RecPaymentTerms: Record "Payment Terms";
        LineNo: Integer;
        RecComInfo: Record "Company Information";
        SplitDate: array[3] of Text[50];
        vgUserIDText: Text[50];
        QRCode: Text;//By Lek Add QR Code
        ShowQR: Boolean;//By Lek Add QR Code
        GenQRInReport: Codeunit "BWK Gen. QR Code Report";//By Lek Add QR Code
                                                          // TempB: Record TempBlob;//By Lek Add QR Code
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        var_NotShowLotSerial: Boolean;
        PageType: Option " ","ต้นฉบับ/Original","สำเนา/Copy";
        PaperType: Option " ","ต้นฉบับและสำเนา";
        NoOfCopy: Integer;
        RowNo: Integer;
        CaptionPaperTypeText: Text[50];
        CaptionPaperTypeTextEng: Text[50];
        RecCommentLine: Record "Sales Comment Line";
        CommentText: Array[5] of Text[100];
}
//Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0016