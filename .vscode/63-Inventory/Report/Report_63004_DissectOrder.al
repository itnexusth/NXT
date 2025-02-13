//Customize BW.WW LEK Wannarat 21-10-2024 
report 63004 "NXT Dissect Order"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63004_DissectOrder.rdl';

    dataset
    {
        dataitem("NXT Dissect Order Header"; "NXT Dissect Order Header")
        {
            column(ComInfo_Picture; CompanyInfor.Picture) { }
            column(No_OutHead; "No.") { }
            column(Item_No_OutHead; "Item No.") { }
            column(Description_OutHead; Description) { }
            column(Sum_Output_Qty_OutHead; "Sum Output Qty.") { }
            column(Due_Date_OutHead; Format("Due Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
            column(Starting_Date_OutHead; Format("Starting Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
            column(Ending_Date_OutHead; Format("Ending Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ComInfo_Text_2; ComInfo_Text[2]) { }
            column(ComInfo_Text_3; ComInfo_Text[3]) { }
            column(ComInfo_Text_4; ComInfo_Text[4]) { }
            column(ComInfo_Text_5; ' ' + ComInfo_Text[5]) { }
            column(ComInfo_Text_6; ComInfo_Text[6]) { }
            column(ComInfo_Text_7; ComInfo_Text[7]) { }
            column(ComInfo_Text_8; ComInfo_Text[8]) { }
            column(CreateDocBy; "User Create By") { }
            column(SplitDate_1; SplitDate[1]) { }
            column(SplitDate_2; SplitDate[2]) { }
            column(SplitDate_3; SplitDate[3]) { }
            column(Sale_Order_No_; "Sale Order No.") { }
            column(ShowQR; ShowQR) { }
            column(QRCode; QRCode) { }

            dataitem(LineOutPut; "Item Journal Line")
            {
                DataItemTableView = sorting("Journal Template Name", "Journal Batch Name", "Document No.", "Line No.") where("Entry Type" = filter("Entry Type"::"Positive Adjmt."));
                DataItemLink = "Journal Template Name" = field("Item Template Name"), "Journal Batch Name" = field("Item Batch Name"), "Document No." = field("No.");

                column(Item_No_QutputLine; "Item No.") { }
                column(Description_QutputLine; Description) { }
                column(Location_QutputLine; "Location Code") { }
                column(Quantity_QutputLine; Quantity) { }
                column(UOM_QutputLine; "Unit of Measure Code") { }
                column(Bin_QutputLine; "Bin Code") { }
            }

            dataitem(LineConsumption; "Item Journal Line")
            {
                DataItemTableView = sorting("Journal Template Name", "Journal Batch Name", "Document No.", "Line No.") where("Entry Type" = filter("Entry Type"::"Negative Adjmt."));
                DataItemLink = "Journal Template Name" = field("Item Template Name"), "Journal Batch Name" = field("Item Batch Name"), "Document No." = field("No.");

                column(Item_No_ConsumpLine; "Item No.") { }
                column(Description_ConsumpLine; Description) { }
                column(Location_ConsumpLine; "Location Code") { }
                column(Quantity_ConsumpLine; Quantity) { }
                column(UOM_ConsumpLine; "Unit of Measure Code") { }
                column(Bin_ConsumpLine; "Bin Code") { }
            }
            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
            begin
                CompanyInfor.GET;
                CompanyInfor.CalcFields(Picture);
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                if SplitDate[1] = '' then begin
                    NewDate := DT2Date(SystemCreatedAt);
                    FunctionCenterII."BWK SplitDatePrintDocument"(NewDate, SplitDate);
                end;

                if ShowQR then
                    QRCode := CUFunction.CreateBarcodeNew("No.");
            end;

        }
    }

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

    trigger OnInitReport()
    begin
        ShowQR := true;
    end;

    var
        CompanyInfor: Record "Company Information";
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        SplitDate: array[3] of Text[5];
        NewDate: Date;
        ShowQR: Boolean;
        CUFunction: Codeunit "BWK Function Center";
        QRCode: Text;

}
//Customize BW.WW LEK Wannarat 21-10-2024 