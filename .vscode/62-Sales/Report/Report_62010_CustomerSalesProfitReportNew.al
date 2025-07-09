/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62010 "NXT Cust-Sales & Profit Report"
{
    Caption = 'Cust-Sales & Profit Report - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62010_Customer-SalesProfitReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    dataset
    {
        dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
        {
            UseTemporary = true;
            column(Doc_Type; "No.") { }
            column(Doc_No_; "Order No.") { }
            column(Posting_Date; "Posting Date") { }
            column(Customer_No_; "Sell-to Customer No.") { }
            column(Line_No_; "Line No.") { }
            column(MonthName; "Description 2") { }
            column(Customer_Name; Description) { }
            column(SalesAmount; "Line Amount") { }
            column(ActualAmount; Amount) { }
            column(ProfitAmt; "Amount Including VAT") { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }
            column(Customers_SearchName; Customers."Search Name") { }

            trigger OnAfterGetRecord()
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
                field(CustomerFilter; CustomerFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Customer Filter';
                    TableRelation = Customer."No.";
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
        CustomerNo: Code[20];
        Month: Integer;
        MonthName: Text;
        SalesAmount: Decimal;
        ActualAmount: Decimal;
        YearFilter, MonthStart, MonthEnd : Integer;
        Line: Integer;
        CustomerFilter: Text;
        ProfitAmt: Decimal;
        TotalGroupMonth: array[12] of Decimal;
        Customers: Record Customer;
        CustLedgEntry: Record "Cust. Ledger Entry";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        Currency: Record Currency;
        TotalAdjCostLCY: Decimal;
        VATAmount: Decimal;
        ProfitLCY: Decimal;
        ProfitPct: Decimal;
        AdjProfitLCY: Decimal;
        AdjProfitPct: Decimal;
        LineQty: Decimal;
        TotalNetWeight: Decimal;
        TotalGrossWeight: Decimal;
        TotalVolume: Decimal;
        TotalParcels: Decimal;
        CreditLimitLCYExpendedPct: Decimal;
        VATPercentage: Decimal;
        AmountInclVAT: Decimal;
        AmountLCY: Decimal;
        CostLCY: Decimal;
        CustAmount: Decimal;
        InvDiscAmount: Decimal;
        VATAmountText: Text[30];
        CurrExchRate: Record "Currency Exchange Rate";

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

    local procedure CalculateTotals(DocumentNo: Code[20]; PriceInclVat: Boolean; DocType: Enum "Sales Document Type")
    var
        CostCalcMgt: Codeunit "Cost Calculation Management";
        IsHandled: Boolean;
    begin
        CustAmount := 0;
        AmountInclVAT := 0;
        InvDiscAmount := 0;
        CostLCY := 0;
        LineQty := 0;
        TotalNetWeight := 0;
        TotalGrossWeight := 0;
        TotalParcels := 0;
        TotalAdjCostLCY := 0;

        case DocType of
            DocType::Invoice:
                begin
                    SalesInvoiceLine.SetRange("Document No.", DocumentNo);
                    if SalesInvoiceLine.Find('-') then
                        repeat
                            CustAmount += SalesInvoiceLine.Amount;
                            AmountInclVAT += SalesInvoiceLine."Amount Including VAT";
                            if PriceInclVat then
                                InvDiscAmount += SalesInvoiceLine."Inv. Discount Amount" / (1 + SalesInvoiceLine."VAT %" / 100)
                            else
                                InvDiscAmount += SalesInvoiceLine."Inv. Discount Amount";
                            CostLCY += SalesInvoiceLine.Quantity * SalesInvoiceLine."Unit Cost (LCY)";
                            LineQty += SalesInvoiceLine.Quantity;
                            TotalNetWeight += SalesInvoiceLine.Quantity * SalesInvoiceLine."Net Weight";
                            TotalGrossWeight += SalesInvoiceLine.Quantity * SalesInvoiceLine."Gross Weight";
                            if SalesInvoiceLine."Units per Parcel" > 0 then
                                TotalParcels += Round(SalesInvoiceLine.Quantity / SalesInvoiceLine."Units per Parcel", 1, '>');
                            if SalesInvoiceLine."VAT %" <> VATPercentage then
                                if VATPercentage = 0 then
                                    VATPercentage := SalesInvoiceLine."VAT %"
                                else
                                    VATPercentage := -1;
                            TotalAdjCostLCY += CostCalcMgt.CalcSalesInvLineCostLCY(SalesInvoiceLine) + CostCalcMgt.CalcSalesInvLineNonInvtblCostAmt(SalesInvoiceLine);
                        until SalesInvoiceLine.Next() = 0;
                end;

            DocType::"Credit Memo":
                begin
                    SalesCrMemoLine.SetRange("Document No.", DocumentNo);
                    if SalesCrMemoLine.Find('-') then
                        repeat
                            CustAmount += SalesCrMemoLine.Amount;
                            AmountInclVAT += SalesCrMemoLine."Amount Including VAT";
                            if PriceInclVat then
                                InvDiscAmount += SalesCrMemoLine."Inv. Discount Amount" / (1 + SalesCrMemoLine."VAT %" / 100)
                            else
                                InvDiscAmount += SalesCrMemoLine."Inv. Discount Amount";
                            CostLCY += SalesCrMemoLine.Quantity * SalesCrMemoLine."Unit Cost (LCY)";
                            LineQty += SalesCrMemoLine.Quantity;
                            TotalNetWeight += SalesCrMemoLine.Quantity * SalesCrMemoLine."Net Weight";
                            TotalGrossWeight += SalesCrMemoLine.Quantity * SalesCrMemoLine."Gross Weight";
                            TotalVolume += SalesCrMemoLine.Quantity * SalesCrMemoLine."Unit Volume";
                            if SalesCrMemoLine."Units per Parcel" > 0 then
                                TotalParcels += Round(SalesCrMemoLine.Quantity / SalesCrMemoLine."Units per Parcel", 1, '>');
                            if SalesCrMemoLine."VAT %" <> VATpercentage then
                                if VATpercentage = 0 then
                                    VATpercentage := SalesCrMemoLine."VAT %"
                                else
                                    VATpercentage := -1;
                            TotalAdjCostLCY += CostCalcMgt.CalcSalesCrMemoLineCostLCY(SalesCrMemoLine) + CostCalcMgt.CalcSalesCrMemoLineNonInvtblCostAmt(SalesCrMemoLine);
                        until SalesCrMemoLine.Next() = 0;
                end;
        end;
    end;

    local procedure InsertSalesInvoice(iMonth: Integer; DateFilter: Date)
    var
        vlCustomer: Record Customer;
    begin
        SalesInvoiceHeader.Reset();
        if CustomerFilter <> '' then
            SalesInvoiceHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        SalesInvoiceHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if SalesInvoiceHeader.FindFirst() then begin
            repeat
                Month := iMonth;
                MonthName := GetMonthText(Month);

                Currency.Initialize(SalesInvoiceHeader."Currency Code");

                CalculateTotals(SalesInvoiceHeader."No.", SalesInvoiceHeader."Prices Including VAT", Enum::"Sales Document Type"::Invoice);

                VATAmount := AmountInclVAT - CustAmount;
                InvDiscAmount := Round(InvDiscAmount, Currency."Amount Rounding Precision");

                if SalesInvoiceHeader."Currency Code" = '' then
                    AmountLCY := CustAmount
                else
                    AmountLCY := CurrExchRate.ExchangeAmtFCYToLCY(WorkDate(), SalesInvoiceHeader."Currency Code", CustAmount, SalesInvoiceHeader."Currency Factor");

                CustLedgEntry.SetCurrentKey("Document No.");
                CustLedgEntry.SetRange("Document No.", SalesInvoiceHeader."No.");
                CustLedgEntry.SetRange("Document Type", CustLedgEntry."Document Type"::Invoice);
                CustLedgEntry.SetRange("Customer No.", SalesInvoiceHeader."Bill-to Customer No.");
                if not CustLedgEntry.IsEmpty() then begin
                    CustLedgEntry.CalcSums("Sales (LCY)");
                    AmountLCY := CustLedgEntry."Sales (LCY)";
                end;

                ProfitLCY := AmountLCY - CostLCY;
                if AmountLCY <> 0 then
                    ProfitPct := Round(100 * ProfitLCY / AmountLCY, 0.1);

                AdjProfitLCY := AmountLCY - TotalAdjCostLCY;

                if AmountLCY <> 0 then
                    AdjProfitPct := Round(100 * AdjProfitLCY / AmountLCY, 0.1);

                if not vlCustomer.Get(SalesInvoiceHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                SalesInvoiceLineReport.Init();
                Line += 1;
                SalesInvoiceLineReport."Document No." := Format(Line);
                SalesInvoiceLineReport."No." := 'Invoice';
                SalesInvoiceLineReport."Order No." := SalesInvoiceHeader."No.";
                SalesInvoiceLineReport."Sell-to Customer No." := SalesInvoiceHeader."Sell-to Customer No.";
                SalesInvoiceLineReport."Line No." := Line;
                SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                SalesInvoiceLineReport."Posting Date" := SalesInvoiceHeader."Posting Date";
                SalesInvoiceLineReport.Description := vlCustomer.Name;
                SalesInvoiceLineReport."Description 2" := MonthName;
                SalesInvoiceLineReport."Line Amount" := AmountLCY; //Sales (LCY)
                SalesInvoiceLineReport.Amount := TotalAdjCostLCY; //Adjusted Cost (LCY)
                SalesInvoiceLineReport."Amount Including VAT" := AdjProfitLCY; //Adjusted Profit (LCY)
                SalesInvoiceLineReport.Insert(true);
            until SalesInvoiceHeader.Next = 0;
        end;
    end;

    local procedure InsertSalesCreditMemo(iMonth: Integer; DateFilter: Date)
    var
        vlCustomer: Record Customer;
    begin
        SalesCrMemoHeader.Reset();
        if CustomerFilter <> '' then
            SalesCrMemoHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        SalesCrMemoHeader.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
        if SalesCrMemoHeader.FindFirst() then begin
            repeat
                Month := iMonth;
                MonthName := GetMonthText(Month);

                Currency.Initialize(SalesCrMemoHeader."Currency Code");

                CalculateTotals(SalesCrMemoHeader."No.", SalesCrMemoHeader."Prices Including VAT", Enum::"Sales Document Type"::"Credit Memo");

                VATAmount := AmountInclVAT - CustAmount;
                InvDiscAmount := Round(InvDiscAmount, Currency."Amount Rounding Precision");

                if SalesCrMemoHeader."Currency Code" = '' then
                    AmountLCY := CustAmount
                else
                    AmountLCY := CurrExchRate.ExchangeAmtFCYToLCY(WorkDate(), SalesCrMemoHeader."Currency Code", CustAmount, SalesCrMemoHeader."Currency Factor");

                ProfitLCY := AmountLCY - CostLCY;

                if AmountLCY <> 0 then
                    ProfitPct := Round(100 * ProfitLCY / AmountLCY, 0.1);

                AdjProfitLCY := AmountLCY - TotalAdjCostLCY;

                if AmountLCY <> 0 then
                    AdjProfitPct := Round(100 * AdjProfitLCY / AmountLCY, 0.1);

                if not vlCustomer.Get(SalesCrMemoHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                SalesInvoiceLineReport.Init();
                Line += 1;
                SalesInvoiceLineReport."Document No." := Format(Line);
                SalesInvoiceLineReport."No." := 'Credit Memo';
                SalesInvoiceLineReport."Order No." := SalesCrMemoHeader."No.";
                SalesInvoiceLineReport."Sell-to Customer No." := SalesCrMemoHeader."Sell-to Customer No.";
                SalesInvoiceLineReport."Line No." := Line;
                SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                SalesInvoiceLineReport."Posting Date" := SalesCrMemoHeader."Posting Date";
                SalesInvoiceLineReport.Description := vlCustomer.Name;
                SalesInvoiceLineReport."Description 2" := MonthName;
                SalesInvoiceLineReport."Line Amount" := -AmountLCY; //Sales (LCY)
                SalesInvoiceLineReport.Amount := -TotalAdjCostLCY; //Adjusted Cost (LCY)
                SalesInvoiceLineReport."Amount Including VAT" := -AdjProfitLCY; //Adjusted Profit (LCY)
                SalesInvoiceLineReport.Insert(true);
            until SalesCrMemoHeader.Next = 0;
        end;
    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297