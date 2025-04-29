/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62014 "NXTSalesProfitCustomerByDay"
{
    Caption = 'Sales Profit Customer By Day - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62014_SalesProfitCustByDay.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Integer; Integer)
        {
            DataItemTableView = sorting(Number) WHERE(Number = FILTER(1));

            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }

            dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
            {
                UseTemporary = true;
                column(ItemNo; "No.") { }
                column(Line_No_; "Line No.") { }
                column(CustomerNo; "Sell-to Customer No.") { }
                column(Item_Des; ItemDes) { }
                column(SalesAmount; Abs("Line Amount")) { }
                column(ActualAmount; Abs(Amount)) { }
                column(Posting_Date; "Posting Date") { }
                column(SalesPersonName; SalesPersonName) { }
                column(Cust_Name; Cust.Name) { }
                column(Quantity; Quantity) { }
                column(Cust_SearchName; Cust."Search Name") { }

                trigger OnAfterGetRecord()
                var
                    Items: Record Item;
                begin
                    if not Items.Get("No.") then
                        Items.Init();

                    ItemDes := Items.Description;

                    Clear(SalesPersonName);
                    Saleperson.Reset();
                    Saleperson.SetRange(Code, SalesInvoiceLineReport.Description);
                    if Saleperson.FindFirst() then
                        SalesPersonName := Saleperson.Name;

                    if (SalesInvoiceLineReport."Line Amount" = 0) and (SalesInvoiceLineReport.Amount = 0) then
                        CurrReport.Skip();

                    if not Cust.Get(SalesInvoiceLineReport."Sell-to Customer No.") then
                        Cust.Init();
                end;
            }

            trigger OnAfterGetRecord()
            var
                i: Integer;
                Litem: Record Item;

            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                Clear(FilterItem);
                Clear(SalesInvoiceLine);
                Clear(ItemLedgerEntry);
                Line := 0;
                FilterItem.SetFilter(Source_No_Filter, CustomerFilter);
                FilterItem.Open();
                WHILE FilterItem.READ DO BEGIN
                    Litem.Reset();
                    Litem.Get(FilterItem.Item_No_);
                    Clear(SalesInvoiceLine);
                    SalesInvoiceLine.SetFilter(Source_No_Filter, '%1', FilterItem.Source_No_);
                    if EndDate = 0D then
                        EndDate := Today;
                    if StartDate <> 0D then
                        SalesInvoiceLine.SetFilter(Posting_Date_Filter, '%1..%2', StartDate, EndDate);
                    SalesInvoiceLine.Open();
                    WHILE SalesInvoiceLine.READ DO BEGIN
                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        ItemNo := SalesInvoiceLine.Item_No_;
                        SalesAmount := SalesInvoiceLine.Sales_Amount__Actual_;
                        ActualAmount := SalesInvoiceLine.Cost_Amount__Actual_;
                        CustomerNo := SalesInvoiceLine.Source_No_;

                        if CustomerNo <> '' then begin
                            Line += 1;
                            SalesInvoiceLineReport.Init();
                            SalesInvoiceLineReport."Document No." := Format(Line);
                            SalesInvoiceLineReport."No." := ItemNo;
                            SalesInvoiceLineReport."Line No." := Line;
                            SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                            SalesInvoiceLineReport."Sell-to Customer No." := CustomerNo;
                            SalesInvoiceLineReport."Posting Date" := SalesInvoiceLine.Posting_Date;
                            SalesInvoiceLineReport."Line Amount" := SalesAmount;
                            SalesInvoiceLineReport.Amount := ABS(ActualAmount);
                            SalesInvoiceLineReport.Description := SalesInvoiceLine.Salespers__Purch__Code;
                            SalesInvoiceLineReport.Quantity := Abs(SalesInvoiceLine.Valued_Quantity);
                            SalesInvoiceLineReport.Insert(true);
                        end;
                    end;
                end;
                InsertSalesInvBeforePost();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(StartDate; StartDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date Start';
                }
                field(EndDate; EndDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date End';
                }
                // field(CustomerFilter; CustomerFilter)
                // {
                //     ApplicationArea = All;
                //     Caption = 'Customer Filter';
                //     TableRelation = Customer."No.";
                // }
            }
        }
    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        if EndDate = 0D then
            EndDate := Today;
        ShowReportFilter := StrSubstNo('%1..%2', StartDate, EndDate);

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
        SalesInvoiceLineReport.DeleteAll(true);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        ShowReportFilter: Text[200];
        ItemNo: Code[20];
        CustomerNo: Code[20];
        Month: Integer;
        MonthName: Text;
        SalesAmount: Decimal;
        ActualAmount: Decimal;
        FilterItem: Query "NXT Item Sales Report";
        SalesInvoiceLine: Query "NXT Item Sales Report";
        ItemLedgerEntry: Query "NXT Item Ledger Entry";
        YearFilter, MonthStart, MonthEnd : Integer;
        Line: Integer;
        ItemFilter: Text;
        SalesHeader: Record "Sales Header";
        Salesline: Record "Sales Line";
        Saleperson: Record "Salesperson/Purchaser";
        ItemDes: Text;
        DateFilter: Date;
        StartDate: Date;
        EndDate: Date;
        SalesPersonName: Text;
        Cust: Record Customer;
        CustomerFilter: Text;

    procedure InsertSalesInvBeforePost()
    begin
        SalesHeader.Reset();
        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Invoice);
        if EndDate = 0D then
            EndDate := Today;
        if StartDate <> 0D then
            SalesHeader.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);

        SalesHeader.SetRange(Status, SalesHeader.Status::Released);
        if SalesHeader.FindFirst() then begin
            repeat
                Salesline.Reset();
                Salesline.SetRange("Document Type", SalesHeader."Document Type");
                Salesline.SetRange("Document No.", SalesHeader."No.");
                Salesline.SetRange(Type, Salesline.Type::Item);
                if Salesline.FindFirst() then begin
                    repeat
                        Line += 1;
                        SalesInvoiceLineReport.Reset();
                        SalesInvoiceLineReport.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                        SalesInvoiceLineReport.SetFilter("Posting Date", '%1', SalesHeader."Posting Date");
                        SalesInvoiceLineReport.SetRange("No.", Salesline."No.");
                        SalesInvoiceLineReport.SetRange(Description, SalesHeader."Salesperson Code");
                        if SalesInvoiceLineReport.FindFirst() then begin
                            SalesInvoiceLineReport."Line Amount" += Salesline."Line Amount";
                            SalesInvoiceLineReport.Amount += Salesline.Quantity * Salesline."Unit Cost";
                            SalesInvoiceLineReport.Quantity += Abs(Salesline.Quantity);
                            SalesInvoiceLineReport.Modify();
                        end
                        else begin
                            SalesInvoiceLineReport.Init();
                            SalesInvoiceLineReport."Document No." := Format(Line);
                            SalesInvoiceLineReport."No." := Salesline."No.";
                            SalesInvoiceLineReport."Line No." := Line;
                            SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                            SalesInvoiceLineReport."Sell-to Customer No." := Salesline."Sell-to Customer No.";
                            SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
                            SalesInvoiceLineReport."Line Amount" += Salesline."Line Amount";
                            SalesInvoiceLineReport.Amount += Salesline.Quantity * Salesline."Unit Cost";
                            SalesInvoiceLineReport.Description := SalesHeader."Salesperson Code";
                            SalesInvoiceLineReport.Quantity += Salesline.Quantity;
                            SalesInvoiceLineReport.Insert(true);
                        end;
                    until Salesline.Next = 0;
                end;
            until SalesHeader.Next = 0;
        end;
    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297