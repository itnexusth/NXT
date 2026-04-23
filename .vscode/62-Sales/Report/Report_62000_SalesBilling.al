report 62000 "NXT Sales Billing"
{
    Caption = 'NXT Sales Billing';
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62000_SalesBilling.rdl';
    dataset
    {
        dataitem(CopyLoop; Integer)
        {
            column(PaperType; PaperType) { }
            column(CaptionPaperTypeText; CaptionPaperTypeText) { }
            column(CaptionPaperTypeTextEng; CaptionPaperTypeTextEng) { }

            dataitem(BWBillingReceiptHeader; "BWK Billing & Receipt Header")
            {
                DataItemTableView = sorting("BWK Document Type", "BWK No.");
                RequestFilterFields = "BWK Document Type", "BWK No.";
                CalcFields = "BWK Amount (LCY)", "BWK Amount";
                column(companyInfor_Picture; companyInfor.Picture) { }
                //Insert 20240425 by NM for ASB2404-0452 >>>
                column(companyInfor_SBQR; companyInfor."BWK SB QR Code") { }
                column(companyInfor_BankName; companyInfor."Bank Name") { }
                column(companyInfor_BankAccountNo; companyInfor."Bank Account No.") { }
                //Insert 20240425 by NM for ASB2404-0452 <<<
                column(PostingDate; format("BWK Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(DocumentDate; format("BWK Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(DocumentNo; "BWK No.") { }
                column(ExchangeRate; ExchangeRate) { }
                column(ComText_1; ComText[1]) { }
                column(ComText_2; ComText[2]) { }
                column(ComText_3; ComText[3]) { }
                column(ComText_4; ComText[4]) { }
                column(ComText_5; ComText[5]) { }
                column(ComText_6; ComText[6]) { }
                column(CustVend_1; CustVend[1]) { }
                column(CustVend_2; CustVend[2]) { }
                column(CustVend_3; CustVend[3]) { }
                column(CustVend_4; CustVend[4]) { }
                column(CustVend_5; CustVend[5]) { }
                column(CustVend_9; CustVend[9]) { }
                column(CustVend_10; CustVend[10]) { }
                column(Payment_Terms_Code; PaymentTerm.description) { }
                column(BW_Amount__LCY_; "BWK Amount (LCY)") { }
                column(AmtText; AmtText) { }
                column(BW_Due_Date; format("BWK Due Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(CreateDocBy; FunctionCenterII."BWK GetNameUSERID"("BWK Create By User")) { }
                column(SplitDate_1; SplitDate[1]) { }
                column(SplitDate_2; SplitDate[2]) { }
                column(SplitDate_3; SplitDate[3]) { }
                column(Contact; "BWK Bill/Pay-to Contact") { }//เปลี่ยนให้มาจับที่header
                column(IsoNo; IsoNo) { } //By MT iso
                column(GTxtRemark; GTxtRemark) { }
                column(BWK_Remaining_Amount__LCY__H; "BWK Remaining Amount (LCY)") { }
                column(BWK_Remaining_Amount_H; "BWK Remaining Amount") { }
                //column(CaptionPaperTypeText; CaptionPaperTypeText) { } //### Customize insert 20230330 by NM for ASB2303-0299

                dataitem("BWK Billing & Receipt Line"; "BWK Billing & Receipt Line")
                {
                    DataItemTableView = sorting("BWK Document Type", "BWK Document No.", "BWK Line No.");
                    DataItemLink = "BWK Document Type" = field("BWK Document Type"), "BWK DOcument No." = field("BWK NO.");

                    column(BW_Source_Document_Date; format("BWK Source Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                    column(BW_Source_Ext__Document_No_; "BWK Source Ext. Document No.") { }
                    column(BW_Source_Posting_Date; format("BWK Source Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                    column(BW_Source_Due_Date; format("BWK Source Due Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                    column(BW_Source_Description; "BWK Source Description") { }
                    column(BW_Source_Amount__LCY_; "BWK Source Amount (LCY)") { }
                    column(BWK_Amount; "BWK Amount") { }
                    column(BWK_Remaining_Amount; "BWK Remaining Amount") { }
                    column(BWK_Remaining_Amount__LCY_; "BWK Remaining Amount (LCY)") { }
                    column(BWK_Amount__LCY_; "BWK Amount (LCY)") { }
                    column(BW_Source_Document_No_; "BWK Source Document No.") { }
                    column(RowNo; RowNo) { }

                    trigger OnAfterGetRecord()
                    begin
                        RowNo += 1;
                    end;
                }
                trigger OnPreDataItem()
                begin
                    companyInfor.get;
                    companyInfor.CalcFields(Picture);
                    companyInfor.CalcFields("BWK SB QR Code");//Insert 20240425 by NM for ASB2404-0452
                end;

                trigger OnAfterGetRecord()
                var
                    NewDate: Date;
                    BillingReceiptLine: Record "BWK Billing & Receipt Line";

                begin
                    FunctionCenter."BWK CompanyinformationByVat"(ComText, "BWK VAT Bus. Posting Group", false);
                    FunctionCenter."BWK ConvExchRate"("BWK Currency Code", "BWK Currency Factor", ExchangeRate);
                    FunctionCenterII."BWK SalesBillingReceiptInformation"(CustVend, "BWK Document Type", "BWK No.");

                    if not PaymentTerm.GET("BWK Payment Terms Code") then
                        PaymentTerm.init;

                    AmtText := FunctionCenter."BWK NumberThaiToText"("BWK Amount (LCY)");


                    NewDate := DT2Date("BWK Create DateTime");
                    FunctionCenterII."BWK SplitDatePrintDocument"(NewDate, SplitDate);
                    //By Mt 14/10/22
                    Clear(IsoNo);
                    GeneledgerSetup.Get();
                    if GeneledgerSetup."BWK Sales Billing ISO" <> '' then
                        IsoNo := GeneledgerSetup."BWK Sales Billing ISO";

                    GTxtRemark := GetBWKRemark();

                    if NoOfCopy = 2 then begin
                        Clear(RowNo);
                    end;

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
                end;

            }
            trigger OnPreDataItem()
            begin
                RowNo := 0;

                if PaperType IN [PaperType::" ", PaperType::"ต้นฉบับ", PaperType::"สำเนา"] then begin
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
                // IF Number = 1 THEN BEGIN
                //     CaptionPaperTypeText := 'ต้นฉบับ';
                //     CaptionPaperTypeTextEng := '/ORIGINAL';
                // END;

                // IF Number = 2 THEN BEGIN
                //     CaptionPaperTypeText := 'สำเนา';
                //     CaptionPaperTypeTextEng := '/COPY';
                // END;

                // Customize...Edit By TP as 02-12-2024 ASB2411-0582
                case PaperType of
                    PaperType::" ", PaperType::"ต้นฉบับ", PaperType::"ต้นฉบับและสำเนา":
                        begin
                            IF Number = 1 THEN BEGIN
                                CaptionPaperTypeText := 'ต้นฉบับ';
                                CaptionPaperTypeTextEng := '/ORIGINAL';
                            end;

                            IF Number = 2 THEN BEGIN
                                CaptionPaperTypeText := 'สำเนา';
                                CaptionPaperTypeTextEng := '/COPY';
                            END;
                        end;

                    PaperType::"สำเนา":
                        begin
                            IF Number = 1 THEN BEGIN
                                CaptionPaperTypeText := 'สำเนา';
                                CaptionPaperTypeTextEng := '/COPY';
                            END;
                        end;
                end;
                // Customize...Edit By TP as 02-12-2024 ASB2411-0582

                Clear(RowNo);
                //Message(CaptionPaperTypeText);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group("BWK Options")
                {
                    Caption = 'Options';
                    //### Customize insert 20230330 by NM for ASB2303-0299 >>>
                    // field(CaptionPaperType; CaptionPaperType)
                    // {
                    //     ApplicationArea = All;
                    //     Caption = 'Payper Type';
                    // }

                    field(PaperType; PaperType)
                    {
                        ApplicationArea = All;
                        Caption = 'Paper Type';
                    }
                    //### Customize insert 20230330 by NM for ASB2303-0299 <<<
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
    var
        ComText: array[10] of Text[250];
        CustVend: array[10] of Text[250];
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        companyInfor: Record "Company Information";
        ExchangeRate: Text[20];
        BranchCode: Text[50];
        SplitDate: Array[3] of Text[5];
        AmtText: Text[1024];
        PaymentTerm: Record "Payment Terms";
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        GTxtRemark: Text;
        CaptionPaperType: Option " ","ต้นฉบับ","สำเนา",;//Customize insert 20230330 by NM for ASB2303-0299
        CaptionPaperTypeText: Text[30];
        PaperType: Option " ","ต้นฉบับ","สำเนา","ต้นฉบับและสำเนา"; // Customize...Edit By TP as 02-12-2024 ASB2411-0582
        NoOfCopy: Integer;
        RowNo: Integer;
        CaptionPaperTypeTextEng: Text[50];
}