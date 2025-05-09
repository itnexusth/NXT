/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62015 "NXTSalesProfitItemByDay"
{
    Caption = 'Sales Profit Item By Day - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62015_SalesProfitItemByDay.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
        {
            UseTemporary = true;
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }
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
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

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
                field(ItemFilter; ItemFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Item No.';
                    TableRelation = Item."No.";
                }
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

        ValueEntry.Reset();
        if ItemFilter <> '' then
            ValueEntry.SetRange("Item No.", ItemFilter);
        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
        ValueEntry.SetRange("Expected Cost", false);
        ValueEntry.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
        ValueEntry.SetFilter(Adjustment, '%1', false);
        if ValueEntry.FindFirst() then begin
            repeat
                ValueEntry2.Reset();
                ValueEntry2.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry2.SetRange("Expected Cost", false);
                ValueEntry2.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
                ValueEntry2.SetFilter(Adjustment, '%1', false);
                ValueEntry2.SetRange("Item No.", ValueEntry."Item No.");
                ValueEntry2.SetRange("Document No.", ValueEntry."Document No.");
                if ValueEntry2.FindFirst() then begin
                    ValueEntry2.CalcSums("Valued Quantity", "Sales Amount (Actual)", "Cost Amount (Actual)");
                    Clear(SalesAmount);
                    Clear(ActualAmount);
                    // ValueEntry.CalcSums("Sales Amount (Actual)", "Cost Amount (Actual)");
                    SalesAmount := ValueEntry2."Sales Amount (Actual)";
                    ActualAmount := ValueEntry2."Cost Amount (Actual)";
                    Line += 1;
                    SalesInvoiceLineReport.Init();
                    SalesInvoiceLineReport."Document No." := Format(Line);
                    SalesInvoiceLineReport."No." := ValueEntry2."Item No.";
                    SalesInvoiceLineReport."Line No." := Line;
                    SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                    SalesInvoiceLineReport."Sell-to Customer No." := CustomerNo;
                    SalesInvoiceLineReport."Posting Date" := ValueEntry2."Posting Date";
                    SalesInvoiceLineReport."Line Amount" := SalesAmount;
                    SalesInvoiceLineReport.Amount := Abs(ActualAmount);
                    SalesInvoiceLineReport.Description := ValueEntry2."Salespers./Purch. Code";
                    SalesInvoiceLineReport.Quantity := Abs(ValueEntry2."Valued Quantity");
                    SalesInvoiceLineReport.Insert(true);
                end;
            until ValueEntry.Next = 0;
        end;
        InsertSalesInvBeforePost();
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
        ValueEntry, ValueEntry2 : Record "Value Entry";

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
                if ItemFilter <> '' then
                    Salesline.SetRange("No.", ItemFilter);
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
                            SalesInvoiceLineReport.Quantity += Salesline.Quantity;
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
                            SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
                            SalesInvoiceLineReport.Amount := Salesline.Quantity * Salesline."Unit Cost";
                            SalesInvoiceLineReport.Description := SalesHeader."Salesperson Code";
                            SalesInvoiceLineReport.Quantity := Salesline.Quantity;
                            SalesInvoiceLineReport.Insert(true);
                        end;
                    until Salesline.Next = 0;
                end;
            until SalesHeader.Next = 0;
        end;
    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297