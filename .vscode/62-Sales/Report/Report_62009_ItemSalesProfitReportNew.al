/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62009 "NXT Item-Sales & Profit Report"
{
    Caption = 'Item-Sales & Profit report - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62009_Item-SalesProfitReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
        {
            UseTemporary = true;
            column(Doc_Type; "Price description") { }
            column(Doc_No_; "Order No.") { }
            column(Posting_Date; "Posting Date") { }
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(Type; Type) { }
            column(Item_No_; "No.") { }
            column(Line_No_; "Line No.") { }
            column(MonthName; "Description 2") { }
            column(Item_Des; Description) { }
            column(SalesAmount; "Line Amount") { }
            column(ActualAmount; Amount) { }
            column(ProfitAmt; ProfitAmt) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }
            column(Customers_SearchName; Customers."Search Name") { }
            column(ItemLedger_EntryNo; "Appl.-to Item Entry") { }
            column(Value_EntryNo; "Appl.-from Item Entry") { }

            trigger OnAfterGetRecord()
            var
                myInt: Integer;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                Clear(ProfitAmt);
                ProfitAmt := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;

                if not Customers.Get("Sell-to Customer No.") then
                    Customers.Init();
            end;
        }

    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(YearFilter; YearFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Year Filter';
                }
                field(MonthStart; MonthStart)
                {
                    ApplicationArea = All;
                    Caption = 'Month Start';
                }
                field(MonthEnd; MonthEnd)
                {
                    ApplicationArea = All;
                    Caption = 'Month End';
                }
                field(ItemFilter; ItemFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Item No.';
                    TableRelation = Item."No.";
                }
            }
        }

        trigger OnOpenPage()
        begin
            YearFilter := Date2DMY(Today, 3);
            MonthStart := 1;
            MonthEnd := 12;
        end;
    }

    trigger OnPreReport()
    var
        i: Integer;
        DateFilter: Date;
    begin
        ShowReportFilter := Format(MonthStart) + '/' + Format(YearFilter) + '...' + Format(MonthEnd) + '/' + Format(YearFilter);

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
        SalesInvoiceLineReport.DeleteAll(true);

        for i := MonthStart to MonthEnd do begin
            DateFilter := DMY2Date(1, i, YearFilter);
            InsertSalesInvoice(i, DateFilter);
            InsertSalesCreditMemo(i, DateFilter);
        end;
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        ShowReportFilter: Text[200];
        ItemNo: Code[20];
        Month: Integer;
        MonthName: Text;
        SalesAmount: Decimal;
        ActualAmount: Decimal;
        YearFilter, MonthStart, MonthEnd : Integer;
        Line: Integer;
        ItemFilter: Text;
        SalesHeader: Record "Sales Header";
        Salesline: Record "Sales Line";
        ProfitAmt: Decimal;
        ValueEntry, AdjValueEntry : Record "Value Entry";
        Customers: Record Customer;
        ItemLedgeEntry: Record "Item Ledger Entry";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";

    local procedure GetMonthText(MonthSeq: Integer): Text
    begin
        MonthName := '';
        case MonthSeq of
            1:
                begin
                    MonthName := 'Jan';
                end;
            2:
                begin
                    MonthName := 'Feb';
                end;
            3:
                begin
                    MonthName := 'Mar';
                end;
            4:
                begin
                    MonthName := 'Apr';
                end;
            5:
                begin
                    MonthName := 'May';
                end;
            6:
                begin
                    MonthName := 'Jun';
                end;
            7:
                begin
                    MonthName := 'Jul';
                end;
            8:
                begin
                    MonthName := 'Aug';
                end;
            9:
                begin
                    MonthName := 'Sep';
                end;
            10:
                begin
                    MonthName := 'Oct';
                end;
            11:
                begin
                    MonthName := 'Nov';
                end;
            12:
                begin
                    MonthName := 'Dec';
                end;
        end;
        exit(MonthName);
    end;

    local procedure InsertSalesInvoice(iMonth: Integer; DateFilter: Date)
    var
        vlItems: Record Item;
        vlSalesInvoiceHeader: Record "Sales Invoice Header";
        vlSalesInvoiceLine: Record "Sales Invoice Line";
    begin
        SalesInvoiceHeader.Reset();
        SalesInvoiceHeader.SetCurrentKey("No.");
        SalesInvoiceHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if SalesInvoiceHeader.FindFirst() then begin
            repeat
                ValueEntry.Reset();
                ValueEntry.SetCurrentKey("Document No.");
                if ItemFilter <> '' then
                    ValueEntry.SetFilter("Item No.", ItemFilter); //1706
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
                ValueEntry.SetRange("Document No.", SalesInvoiceHeader."No.");
                if ValueEntry.FindFirst() then begin
                    repeat
                        Month := iMonth;
                        MonthName := GetMonthText(Month);

                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        if not vlItems.Get(ValueEntry."Item No.") then
                            vlItems.Init();

                        SalesAmount := ValueEntry."Sales Amount (Actual)";
                        ActualAmount := ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Non-Invtbl.)";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := ValueEntry."Item No.";
                        SalesInvoiceLineReport."Price description" := 'Invoice';
                        SalesInvoiceLineReport."Order No." := ValueEntry."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := ValueEntry."Source No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                        SalesInvoiceLineReport."Posting Date" := ValueEntry."Posting Date";
                        SalesInvoiceLineReport.Description := vlItems.Description;
                        SalesInvoiceLineReport."Description 2" := MonthName;
                        SalesInvoiceLineReport."Line Amount" := SalesAmount;
                        SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Appl.-from Item Entry" := ValueEntry."Entry No.";
                        SalesInvoiceLineReport."Appl.-to Item Entry" := ValueEntry."Item Ledger Entry No.";
                        SalesInvoiceLineReport.Insert(true);
                    until ValueEntry.Next = 0;
                end;
            until SalesInvoiceHeader.Next() = 0;
        end;

        //Insert Invoice type GL
        vlSalesInvoiceHeader.Reset();
        vlSalesInvoiceHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if vlSalesInvoiceHeader.FindFirst() then begin
            repeat
                vlSalesInvoiceLine.Reset();
                vlSalesInvoiceLine.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
                vlSalesInvoiceLine.SetRange(Type, vlSalesInvoiceLine.Type::"G/L Account");
                vlSalesInvoiceLine.SetRange("Document No.", vlSalesInvoiceHeader."No.");
                if vlSalesInvoiceLine.FindFirst() then begin
                    repeat
                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        SalesAmount := vlSalesInvoiceLine."Line Amount";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := vlSalesInvoiceLine."No.";
                        SalesInvoiceLineReport."Price description" := 'Invoice';
                        SalesInvoiceLineReport."Order No." := vlSalesInvoiceLine."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesInvoiceLine."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesInvoiceLine."Posting Date";
                        SalesInvoiceLineReport.Description := SalesInvoiceLineReport.Description;
                        SalesInvoiceLineReport."Description 2" := MonthName;
                        SalesInvoiceLineReport."Line Amount" := SalesAmount;
                        // SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport.Insert(true);
                    until vlSalesInvoiceLine.Next() = 0;
                end;
            until vlSalesInvoiceHeader.Next() = 0;
        end;
    end;

    local procedure InsertSalesCreditMemo(iMonth: Integer; DateFilter: Date)
    var
        vlItems: Record Item;
        vlSalesCrMemoHeader: Record "Sales Cr.Memo Header";
        vlSalesCrMemoLine: Record "Sales Cr.Memo Line";
    begin
        SalesCrMemoHeader.Reset();
        SalesCrMemoHeader.SetCurrentKey("No.");
        SalesCrMemoHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if SalesCrMemoHeader.FindFirst() then begin
            repeat
                ValueEntry.Reset();
                ValueEntry.SetCurrentKey("Document No.");
                if ItemFilter <> '' then
                    ValueEntry.SetFilter("Item No.", ItemFilter); //1706
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Credit Memo");
                ValueEntry.SetRange("Document No.", SalesCrMemoHeader."No.");
                if ValueEntry.FindFirst() then begin
                    repeat
                        Month := iMonth;
                        MonthName := GetMonthText(Month);

                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        if not vlItems.Get(ValueEntry."Item No.") then
                            vlItems.Init();

                        SalesAmount := ValueEntry."Sales Amount (Actual)";
                        ActualAmount := ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Non-Invtbl.)";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := ValueEntry."Item No.";
                        SalesInvoiceLineReport."Price description" := 'Credit Memo';
                        SalesInvoiceLineReport."Order No." := ValueEntry."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := ValueEntry."Source No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                        SalesInvoiceLineReport."Posting Date" := ValueEntry."Posting Date";
                        SalesInvoiceLineReport.Description := vlItems.Description;
                        SalesInvoiceLineReport."Description 2" := MonthName;
                        SalesInvoiceLineReport."Line Amount" := SalesAmount;
                        SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Appl.-from Item Entry" := ValueEntry."Entry No.";
                        SalesInvoiceLineReport."Appl.-to Item Entry" := ValueEntry."Item Ledger Entry No.";
                        SalesInvoiceLineReport.Insert(true);
                    until ValueEntry.Next = 0;
                end;
            until SalesCrMemoHeader.Next() = 0;
        end;

        //Insert Credit Memo type GL
        vlSalesCrMemoHeader.Reset();
        vlSalesCrMemoHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if vlSalesCrMemoHeader.FindFirst() then begin
            repeat
                vlSalesCrMemoLine.Reset();
                vlSalesCrMemoLine.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
                vlSalesCrMemoLine.SetRange(Type, vlSalesCrMemoLine.Type::"G/L Account");
                vlSalesCrMemoLine.SetRange("Document No.", vlSalesCrMemoHeader."No.");
                if vlSalesCrMemoLine.FindFirst() then begin
                    repeat
                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        SalesAmount := vlSalesCrMemoLine."Line Amount";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := vlSalesCrMemoLine."No.";
                        SalesInvoiceLineReport."Price description" := 'Credit Memo';
                        SalesInvoiceLineReport."Order No." := vlSalesCrMemoLine."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesCrMemoLine."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesCrMemoLine."Posting Date";
                        SalesInvoiceLineReport.Description := SalesInvoiceLineReport.Description;
                        SalesInvoiceLineReport."Description 2" := MonthName;
                        SalesInvoiceLineReport."Line Amount" := -SalesAmount;
                        // SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport.Insert(true);
                    until vlSalesCrMemoLine.Next() = 0;
                end;
            until vlSalesCrMemoHeader.Next() = 0;
        end;
    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297