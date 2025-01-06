
report 63008 "NXT Assembly Packing-List"
{
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63008_AssemblyPacking-List.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem("Item Ledger Entry"; "Item Ledger Entry")
        {
            RequestFilterFields = "Item No.", "Location Code", "BWK Bin Code";
            DataItemTableView = where("NXT Production" = const(true));
            column(Item_No_; "Item No.") { }
            column(Description; Description) { }
            column(Unit_of_Measure_Code; "Unit of Measure Code") { }
            column(Posting_Date; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(Quantity; Quantity) { }
            column(Location_Code; "Location Code") { }
            column(BWK_Bin_Code; "BWK Bin Code") { }
            column(Document_No_; "Document No.") { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(ShowReportFilter; ShowReportFilter) { }

            trigger OnAfterGetRecord()
            var
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
            end;
        }

    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupOption)
                {
                    field(AsOfDate; AsOfDate)
                    {
                        ApplicationArea = All;

                    }
                }
            }
        }
    }
    trigger OnInitReport()
    begin
        AsOfDate := Today;
    end;

    trigger OnPreReport()
    begin

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);

        if AsOfDate <> 0D then
            "Item Ledger Entry".SetFilter("Posting Date", '..%1', AsOfDate);

        ShowReportFilter := "Item Ledger Entry".GETFILTERS;
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        AsOfDate: Date;
        ShowReportFilter: Text[200];

}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297