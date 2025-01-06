/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
report 62008 "NXT Sales Return Receipt"
{
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62008_SalesReturnReceipt.rdl';
    PreviewMode = PrintLayout;
    UseRequestPage = false;
    UseSystemPrinter = true;
    Caption = 'Sales Return Receipt';

    dataset
    {
        dataitem(Integer; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem(DataItem1; "Return Receipt Header")
            {
                column(CompanyInfoPicture; CompanyInfo.Picture) { }
                column(ComInfo_Text_1; CompText[1]) { }
                column(ComInfo_Text_2; CompText[2]) { }
                column(ComInfo_Text_3; CompText[3]) { }
                column(ComInfo_Text_4; CompText[4]) { }
                column(ComInfo_Text_5; CompText[5]) { }
                column(ComInfo_Text_6; CompText[6]) { }
                column(ComInfo_Text_7; CompText[7]) { }
                column(ComInfo_Text_8; CompText[8]) { }
                column(SelltoCustomerNo_ReturnReceiptHeader; "Sell-to Customer No.") { }
                column(No_ReturnReceiptHeader; "No.") { }
                column(PostingDate_ReturnReceiptHeader; "Posting Date") { }
                column(DueDate_ReturnReceiptHeader; "Due Date") { }
                column(var_PaymentermDesc; var_PaymentermDesc) { }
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
                column(PrintUSERID; CodeUnitFunctionII."BWK GetNameUSERID"("User ID")) { }
                column(SplitDate_1; SplitDate[1]) { }
                column(SplitDate_2; SplitDate[2]) { }
                column(SplitDate_3; SplitDate[3]) { }
                column(IsoNo; IsoNo) { } //By MT iso
                column(PageType; PageType) { } //Customize insert 20230331 ASB2303-0419 by MT

                dataitem(DataItem2; "Return Receipt Line")
                {
                    DataItemLink = "Document No." = FIELD("No.");
                    column(No_ReturnReceiptLine; "No.") { }
                    column(LocationCode_ReturnReceiptLine; "Location Code") { }
                    column(Description_ReturnReceiptLine; Description) { }
                    column(Description2_ReturnReceiptLine; "Description 2") { }
                    column(Quantity_ReturnReceiptLine; Quantity) { }
                    column(UnitCostLCY_ReturnReceiptLine; "Unit Cost (LCY)") { }
                    column(UnitofMeasureCode_ReturnReceiptLine; "Unit of Measure Code") { }
                    column(LineNo; LineNo) { }
                    column(Line_Line_No_; "Line No.") { }
                    column(RowNo; RowNo) { }
                    column(NXT_Return_Case; "NXT Return Case") { }

                    dataitem(ItemLedgerEntry; "Item Ledger Entry")
                    {
                        DataItemTableView = sorting("Entry No.");
                        DataItemLink = "Document No." = field("Document No."), "Document Line No." = field("Line No."), "Item No." = FIELD("No.");
                        column(Tracking_Lot_No_; "Lot No.") { }
                        column(Tracking_Serial_No_; "Serial No.") { }
                        column(Tracking_Quantity__Base_; Quantity) { }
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
                        if "No." <> '' then
                            LineNo += 1;

                        if "No." <> '' then
                            RowNo += 1;
                    end;
                }

                trigger OnAfterGetRecord()
                begin

                    CodeUnitFunction."BWK CompanyinformationByVat"(CompText, "VAT Bus. Posting Group", FALSE);
                    CodeUnitFunctionII."BWK SalesPostedCustomerInformation"(1, "No.", CustInfo_Text, 1);
                    CodeUnitFunctionII."BWK SalesPostedCustomerInformation"(1, "No.", ShipInfo_Text, 2);

                    IF "Payment Terms Code" <> '' THEN BEGIN
                        PaymentTerms.GET("Payment Terms Code");
                        var_PaymentermDesc := PaymentTerms.Description;
                    END;

                    if SplitDate[1] = '' then begin
                        CodeUnitFunctionII."BWK SplitDatePrintDocument"("Posting Date", SplitDate);
                    end;

                    //By Mt 14/10/22
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Sales Return Receipt ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Sales Return Receipt ISO";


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
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(PaperType; PaperType)
                {
                    ApplicationArea = All;
                    Caption = 'Paper Type';
                }
            }

        }
    }



    trigger OnInitReport()
    begin
        //CodeUnitFunction."BWK CompanyInformation"(CompText, FALSE);
        CompanyInfo.CALCFIELDS(Picture);
    end;


    var
        CompanyInfo: Record "Company Information";
        CodeUnitFunction: Codeunit "BWK Function Center";
        CodeUnitFunctionII: Codeunit "BWK Function Center II";
        DimensionSetEntry: Record "Dimension Set Entry";
        CompText: array[10] of Text[250];
        CustInfo_Text: array[10] of Text[250];
        ShipInfo_Text: array[10] of Text[250];
        SalesComment: array[100] of Text[80];
        LineNo: Integer;
        VATText: Text[30];
        TotalAmt: array[100] of Decimal;
        var_GrandTotalAmtTH: Text[250];
        var_PaymentermDesc: Code[20];
        PaymentTerms: Record "Payment Terms";
        CurrencyCode: Code[10];
        CurrencyRate: Decimal;
        TrackingSpecification: Record 336;
        ver_ExpireDate: Text;
        ver_SerialNo: Text;
        ver_LotNo: Text;
        SplitDate: array[3] of Text[5];
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        PageType: Option " ","ต้นฉบับ/Original","สำเนา/Copy";
        PaperType: Option " ","ต้นฉบับและสำเนา";
        NoOfCopy: Integer;
        RowNo: Integer;
        CaptionPaperTypeText: Text[50];
        CaptionPaperTypeTextEng: Text[50];

}