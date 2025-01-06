/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
report 62010 "NXT Cust-Sales & Profit Report"
{
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62010_Customer-SalesProfitReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem("Sales Invoice Line"; "Sales Invoice Line")
        {
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(Posting_Date; Date2DMY("Posting Date", 2)) { }
            column(Amount; Amount) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }


            dataitem("Cust. Ledger Entry"; "Cust. Ledger Entry")
            {
                DataItemLink = "Document No." = field("Document No.");
                DataItemTableView = where("Document Type" = filter(Invoice), "Remaining Amount" = filter(< 0));
                column(CustAmount; Amount) { }
            }

            trigger OnAfterGetRecord()
            var
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
            end;
        }

    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        ShowReportFilter := "Sales Invoice Line".GETFILTERS;

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        ShowReportFilter: Text[200];

}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297