// Customize...Edit By TP as 24-10-2024 ASB2410-0445
report 63001 "NXT Delivery Note"
{
    // UsageCategory = Documents;
    RDLCLayout = './.vscode/63-Inventory/ReportDesigner/Report_63001_NXTDeliveryNote.rdl';
    DefaultLayout = RDLC;
    Caption = 'NXT Delivery Note';
    // ApplicationArea = All;

    dataset
    {
        dataitem("Transfer Header"; "Transfer Header")
        {
            column(Location_Filter; "Location Filter") { }
            column(Transfer_from_Code; "Transfer-from Code") { }
            column(Transfer_to_Code; "Transfer-to Code") { }
            column(External_Document_No_; "External Document No.") { }
            column(Direct_Transfer; "Direct Transfer") { }
            column(No_; "No.") { }
            column(Posting_Date; "Posting Date") { }
            column(ComText_1; ComText[1]) { }
            column(ComText_2; ComText[2]) { }
            column(ComText_3; ComText[3]) { }
            column(ComText_4; ComText[4]) { }
            column(ComText_5; ComText[5]) { }
            column(ComText_6; ComText[6]) { }
            column(CompanyInfor_picture; CompanyInfor.Picture) { }
            column(Text0011; Text0011) { }
            column(Text0022; Text0022) { }
            column(SplitDate_1; SplitDate[1]) { }
            column(SplitDate_2; SplitDate[2]) { }
            column(SplitDate_3; SplitDate[3]) { }
            column(IsoNo; IsoNo) { } //By MT iso
            column(ShowQR; ShowQR) { }//By Lek Add QR Code
            column(QRCode; QRCode) { }//By Lek Add QR Code        

            column(NXTTransfertoCustomerNo; "NXT Transfer to Customer No.") { }
            column(NXTCustomerName; NXTCustomerName) { }
            column(NXTCustomerAddress; NXTCustomerAddress) { }
            column(NXTCustomerAddress2; NXTCustomerAddress2) { }
            column(NXTCustomerCity; NXTCustomerCity) { }
            column(NXTCustomerPostCode; NXTCustomerPostCode) { }
            column(NXTBranchCode; BranchName) { }

            dataitem("Transfer Line"; "Transfer Line")
            {
                DataItemTableView = sorting("Document No.", "Line No.") where("Outstanding Quantity" = filter(<> 0));
                DataItemLinkReference = "Transfer Header";
                DataItemLink = "Document No." = field("No.");

                column(Document_No_; "Document No.") { }
                column(Line_No_; "Line No.") { }
                column(Item_No_; "Item No.") { }
                column(Description; Description) { }
                column(Description_2; "Description 2") { }
                column(Transfer_from_Bin_Code; "Transfer-from Bin Code") { }
                column(Transfer_To_Bin_Code; "Transfer-To Bin Code") { }
                column(Net_Weight; "Net Weight") { }
                column(Quantity; Quantity) { }
                column(Quantity_Received; "Quantity Received") { }
                column(Quantity_Shipped; "Quantity Shipped") { }
                column(Unit_of_Measure; "Unit of Measure") { }
                column(Unit_of_Measure_Code; "Unit of Measure Code") { }
                column(Variant_Code; "Variant Code") { }
                column(LineNo; LineNo) { }
                column(Qty; Qty) { }

                dataitem("Reservation Entry"; "Reservation Entry")
                {
                    DataItemTableView = sorting("Entry No.", Positive) WHERE(Quantity = FILTER(> 0));
                    DataItemLink = "Source ID" = field("Document No."), "Item No." = field("Item No."), "Source Ref. No." = field("Line No.");

                    column(LotAndSeries; LotAndSeries) { }
                    column(Reservetion_Quantity; Quantity) { }
                    column(Reservetion_Expiration_Date; format(Reservetion_Expiration_Date, 0, '<Day,2>/<Month,2>/<Year4>')) { }

                    column(Tracking_Lot_No_; "Lot No.") { }
                    column(Tracking_Serial_No_; "Serial No.") { }
                    column(ver_SerialNo; ver_SerialNo) { }
                    column(ver_LotNo; ver_LotNo) { }
                    column(ver_ExpireDate; ver_ExpireDate) { }

                    trigger OnAfterGetRecord()
                    var
                        LRecItemLedger: Record "Item Ledger Entry";
                    begin
                        if "Lot No." = '' then
                            ver_LotNo := '' else
                            ver_LotNo := 'Lot No. : ';

                        if "Serial No." = '' then
                            ver_SerialNo := '' else
                            ver_SerialNo := 'Serial No. : ';

                        LRecItemLedger.Reset();
                        LRecItemLedger.SetFilter("Item No.", "Item No.");
                        LRecItemLedger.SetFilter("Lot No.", "Lot No.");
                        LRecItemLedger.SetFilter("Serial No.", "Serial No.");
                        //Message('%1', LRecItemLedger.GetFilters);
                        if LRecItemLedger.FindFirst() then begin
                            Reservetion_Expiration_Date := LRecItemLedger."Expiration Date"
                        end;

                        if Reservetion_Expiration_Date = 0D then
                            ver_ExpireDate := '' else
                            ver_ExpireDate := 'Expire Date : ';
                    end;
                }
                trigger OnAfterGetRecord()
                var
                    LRecItemLedger: Record "Item Ledger Entry";
                    LReservation: Record "Reservation Entry";
                begin

                    if "Item No." <> '' then
                        LineNo += 1;
                end;


            }

            trigger OnPreDataItem()
            begin
                CompanyInfor.GET;
                CompanyInfor.CalcFields(Picture);
                FunctionCenter."BWK CompanyInformation"(ComText, false);
                FilterDescription := GetFilters;

                //By Mt 14/10/22
                Clear(IsoNo);
                GeneledgerSetup.Get();
                if GeneledgerSetup."BWK Tranfer Order ISO" <> '' then
                    IsoNo := GeneledgerSetup."BWK Tranfer Order ISO";

            end;

            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                NewDate: Date;
                CustBranch: Record "BWK Customer & Vendor Branch";
            begin

                if SplitDate[1] = '' then begin
                    NewDate := "Posting Date";
                    SplitDate[1] := Format(NewDate, 0, '<Day,2>');
                    SplitDate[2] := Format(NewDate, 0, '<Month,2>');
                    SplitDate[3] := Format(NewDate, 0, '<Year4>');
                end;

                LDocNo := Format("No.");
                QRCode := FunctionCenter.CreateBarcode(LDocNo);//27072022 By Lek Edit Change Code Function QR Code LCL v20

                // Set Address 
                if ("Transfer Header"."NXT Branch Code" <> '') AND (NOT "Transfer Header"."NXT Head Office") then begin
                    if not CustBranch.Get(CustBranch."BWK Source Type"::Customer, "Transfer Header"."NXT Transfer to Customer No.", "Transfer Header"."NXT Head Office", "Transfer Header"."NXT Branch Code") then
                        CustBranch.Init();

                    NXTCustomerName := CustBranch."BWK Name";
                    NXTCustomerAddress := CustBranch."BWK Address";
                    NXTCustomerAddress2 := CustBranch."BWK Province";
                    NXTCustomerCity := CustBranch."BWK Post Code";
                    NXTCustomerPostCode := CustBranch."BWK Phone No." + ' ' + CustBranch."BWK Fax No.";

                end else begin
                    NXTCustomerName := "Transfer Header"."NXT Customer Name";
                    NXTCustomerAddress := "Transfer Header"."NXT Customer Address";
                    NXTCustomerAddress2 := "Transfer Header"."NXT Customer Address 2";
                    NXTCustomerCity := "Transfer Header"."NXT Customer City";
                    NXTCustomerPostCode := "Transfer Header"."NXT Customer Post Code";
                end;
                // Set Address 


                //Set Branch Code >>>>>
                if (("Transfer Header"."NXT Head Office") OR ("Transfer Header"."NXT Branch Code" = '')) then
                    BranchName := '(สำนักงานใหญ่/Head Office)'
                else
                    BranchName := StrSubstNo('(สาขาที่ %1)', CustBranch."BWK Branch Code");
                //Set Branch Code <<<<<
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
            }

        }
    }
    //End By Lek Add QR Code

    var
        Text0011: Boolean;
        Text0022: Boolean;
        ShipmentMethod: Record "Shipment Method";
        FormatAddr: Codeunit "Format Address";
        TransferFromAddr: array[8] of Text[100];
        TransferToAddr: array[8] of Text[100];
        LineNo: Integer;
        ComText: array[10] of Text[250];
        CompanyInfor: Record "Company Information";
        FunctionCenter: Codeunit "BWK Function Center";
        FilterDescription: Text[1024];
        Text001: Label 'ต้นฉบับ';
        Text002: Label 'สำเนา';
        Text003: Text;
        TexttoBarcode: Text;
        Item: Record Item;
        Location: Record Location;
        Qty: Decimal;
        LotAndSeries: Text;
        SplitDate: array[3] of Text[50];
        ver_ExpireDate: Text;
        ver_SerialNo: Text;
        ver_LotNo: Text;
        Reservetion_Expiration_Date: Date;
        GeneledgerSetup: Record "General Ledger Setup";
        IsoNo: Text[50];
        ShowQR: Boolean;//By Lek Add QR Code
        QRCode: Text;//By Lek Add QR Code
        LotNo: Code[20];
        SerialNo: Code[20];
        BranchName: Text[100];
        NXTCustomerAddress: Text;
        NXTCustomerAddress2: Text;
        NXTCustomerCity: Text;
        NXTCustomerPostCode: Text;
        NXTCustomerName: text;
}